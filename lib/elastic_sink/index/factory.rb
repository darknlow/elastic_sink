module ElasticSink
  module Index
    class Factory
      attr_reader :index, :repository, :coll, :doc
      attr_accessor :data

      def initialize(index)
        @index = index
        @repository = index.repository
      end

      def coll
        index.colections[data[:collection]]
      end

      def doc
        data[:doc]
      end

      def build!(data, built={})
        @data = data
        built[:assocs] = dig_assoc_ids
        assocs = coll.repo.find_many(built[:assocs])
        coll.attributes.each do |at|
          built[at.path] = at.value(data, assocs)
        end
        built
      end

      def delete_combined!(data, es_doc)
        @data = data
        coll.unique_attributes.each do |attr|
          es_doc.delete_key(attr.path)
        end
      end

      def refresh!(name, found, assoc_found)
        index.associations[name].each do |assoc|
          assoc.traverse_es_path(found) do |trav|
            assoc.refresh!(trav, assoc)
          end
        end
      end

      def build_many(coll, docs)
        result = []
        assocs = coll.repo.get_many(batch)
        docs.each do |doc|
          result << build(doc, coll, assocs)
        end
        result
      end

      private

      def dig_assoc_ids
        assocs = {}
        index.associations.each do |assoc|
          result = []
          assoc.traverse_mongo_path(doc) { |trav| result << trav[assoc.mongo_path] }
          assocs[assoc.read_alias] = result
        end
        assocs
      end
    end
  end
end
