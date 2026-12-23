module ElasticSink
  class ElasticAdmin
    class << self

      init_es_client
      
      def init_es_client
        @client = EsClient.new
      end

      def create(index)
        attempts = 0
        begin
          name =
          client.indices.create(
            index: index.build_name(Time.now.to_i),
            body: { aliases: { index.staging_alias } }
        rescue IndexExists => e
          attempts += 1
          sleep(1)
          retry if attempts < 10
          raise e
        end
      end

      def delete(index)
      end

      def update_aliases(index)
        old_index = index.name
        alias_update = { body: { actions: [
          { remove: { index: index.name, alias: index.staging_alias },
            add: { index: index.name, alias: index.read_alias }}]}}
        if old_index
          alias_update[:body][:actions] << {
            remove_index: { index: old_index }}
        end
        client.indices.update alias_update
      end
    end
  end
end
