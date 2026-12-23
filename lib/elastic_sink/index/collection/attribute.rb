module EsIndexer
  module Collection
    class Attribute
      attr_accessor :data, :assocs
      attr_reader :name, :options, :body, :parent, :path, :abs_path, :mongo_path

      def initialize(conf, parent=nil)
        @name = conf[:args].first
        @options = conf[:args].last
        @body = conf[:body]
        @parent = parent
        init_paths
        custom_init
      end

      def value(mongo_data, assoc_data)
        raise NoMethodError
      end

      def traverse_path(doc, path)
        name = path.top
        if path.empty?
          yield doc
          return
        end
        return traverse_path(value, path) if value.is_a? Hash
        if value.is_a? Array
          value.each { |elem| traverse_path(elem, path.dup) }
        end
      end

      def traverse_mongo_path(doc)
        traverse_path(doc, mongo_abs_path)
      end

      def traverse_es_path(doc)
        traverse_path(doc, abs_path)
      end

      private

      def init_paths
        @path = options[:as] || name
        @abs_path = [ *parent.es_abs_path, path ]
        @mongo_path = name
        @mongo_abs_path = [ *parent.mongo_path, name ]
      end

      def custom_init
      end
    end
  end
end
