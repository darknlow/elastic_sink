module EsIndexer
  module Collection
    class Field < Attribute
      attr_reader :data

      def value(mongo_data, assocs)
        @data = mongo_data[mongo_path]
        data || instance_exec(&transform)
      end
    end
  end
end
