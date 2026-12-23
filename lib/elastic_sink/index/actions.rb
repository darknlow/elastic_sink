module ElasticSink
  module Index
    module Actions
      def insert(data)
        built = {}
        built = repo.find_combined(data) || {} if combined?
        factory.build!(built, data)
        repo.insert found
      end

      # repo.insert and repo.delete handles the ref_count updates
      # This is an upsert to comply with eventual consistency.
      def update(data)
        found = combined ? 
          repo.find_combined(data) : repo.find(data.id)
        factory.build!(found, data)
        repo.insert found
      end

      # Silent fail of delete when record does not exist to comply 
      # with eventual consistency.
      def delete(data)
        return repo.delete(data.id) unless index.combined?
        found = repo.find_combined(data)
        return repo.delete(data.id) if found.ref_count <= 1
        factory.delete_combined!(found)
        repo.insert(found)
      end
    end

    def update_references(data)
      repo.get_by_assoc(data.id, data.coll_name).each do |batch|
        docs = []
        batch.each do |doc|
          docs << index.refresh!(doc, assoc)
        end
        result = repo.insert_many(docs)
        if result.errors.detect("index not found")
          indexes.each(&:version_check)
        end
      end
    end
  end
end
