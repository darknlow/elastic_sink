module EsIndexer
  module Collection
    class HasOne < Association
      attr_reader :inline_id

      def custom_init
        @mongo_path = "#{name}_id"
      end

      def value(data, assocs)
        id = data[mongo_path]
        assoc = assocs[index.read_alias][id]
        policy.value(assoc)
      end

      def refresh(data, assoc)
        data[path] = policy.value(assoc)
      end
    end
  end
end
