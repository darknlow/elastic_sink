module EsIndexer
  module Collection
    class Namespaced < Attribute
      include BaseConf

      attr_accessor :attributes

      def custom_init
        init_attributes self
      end

      def value(doc, assocs)
        result = {}
        attributes.each do |at|
          result[at.path] = at.value(doc, assocs)
        end
        result
      end
    end
  end
end
