module EsIndexer
  module Collection
    class FieldArray < Namespaced
      def value(data)
        result = []
        data[name].each do |elem|
          result << super elem
        end
        result
      end
    end
  end
end
