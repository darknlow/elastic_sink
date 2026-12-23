module EsIndexer
  module Collection
    class HasMany < Association
      def value(mongo_data, assocs)
        result = []
        mongo_data[mongo_path].each do |id|
          assoc = assocs[index.read_alias][id]
          result << policy.value(assoc)
        end
        result
      end

      def refresh(es_data, assoc)
        arr = es_data[path]
        index = arr.find { |elem| elem[:id] == assoc[:id] }
        arr[index] = assoc
      end
    end
  end
end
