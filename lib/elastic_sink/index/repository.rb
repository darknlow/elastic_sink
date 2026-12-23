module ElasticSink
  module Index
    class Repository
      attr_reader :index, :client

      def initialize(index)
        @index = index
        @client = EsClient.client
      end

      def find_combined(data)
        search(data.key => data.id)
      end

      def find(id)
        search(id: id)
      end

      def search(params)
        client.search(
          index: index.read_alias,
          body: { query: { term: params } } })
      end

      def find_by_assoc(name, id)
        match = { assocs: { name => id } }
        search match
      end

      def aliases
        client.indices.get_alias(index: index.read_alias)
      rescue ::Elasticsearch::Transport::Transport::Errors::NotFound => e
        raise IndexNotFound, "Cold start - index does not exist"
      end

      def delete(id)
        client.delete(id: id)
      end

      # I need optimistic locking, ES provides the means. Consuming
      # from multiple topics, one per collection, so there's a
      # race condition with combined indexes or reference updates.
      def insert(doc)
      end

      def insert_many(docs)
      end

      # TODO Paginate results with "search_after"
      def self.get_by_assoc(id, coll)
        client.msearch(assocs: { coll => { id: { id }}})
      end

      def self.find_many(params)
        match = []
        params.each do |ind, ids|
          match << { index: ind }
          match << {  { query: { ids: { values: ids }}}}
        end
        result = {}
        client.msearch(match)['responses']. each do |resp|
          hits = resp['hits']['hits']
          ind = hit['_index']
          result[ind] = {}
          hits.each do |record|
            id = hit['_id']
            result[id] = record
          end
        end
        result 
      end
    end
  end
end
