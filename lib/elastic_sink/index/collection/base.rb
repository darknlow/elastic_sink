require "starman/configurable"

module EsIndexer
  module Collection
    module Base
      include Starman::Configurable

      attr_accessor :source, :name, :attributes

      key_attr :fields
      list_attr :has_one
      list_attr :has_many
      list_attr :field
      list_attr :array
      list_attr :object

      private

      def init_attributes(parent=nil)
        @attributes = {}
        conf.list.each do |conf|
          type = conf[:name].camelize.constantize
          attr_class = Class.new(type)
          @attributes << attr_class.new(conf, parent)
        end
        conf.fields[:args].each do |name|
          @attributes << Field.new(args: [name], parent)
        end
      end

    end
  end
end
