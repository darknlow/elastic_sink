require "starman/configurable"

module ElasticSink
  module Index
    class Collection
      include Collection::BaseConf

      attr_reader :associations, :key, :unique_attributes

      key_attr :id
      key_attr :one_to_many

      def initialize(name)
        @name = name
        add_key_field if combined?
        init_attributes
        init_associations
      end

      def combined?
        id ? true : false
      end

      def add_key_field
        @key = "#{name}_id"
        self.class.field :id, as: key
      end

      def set_unique_attributes(collections)
        @unique_attributes = attributes.dup
        collections.values.each do |c|
          next if c == self
          @unique_attributes.delete_if do |at| 
            c.attributes.find { |f| f.path == at.path }
          end
        end
      end

      private

      def init_associations
        @associations = dig_associations(attributes)
      end

      def dig_associations(attributes)
        result = []
        attributes.each do |at|
          next if at.is_a? Field
          next result << at if at.is_a? Association
          result.concat dig_associations(at.attributes)
        end
        result
      end
    end
  end
end
