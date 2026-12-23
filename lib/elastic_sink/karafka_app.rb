# frozen_string_literal: true

require "starafka/karafka_app"

# TODO Add this sort of functionality to Starafka. Also the
# option to append to the config.
module ElasticSink
  class KarafkaApp < Starafka::KarafkaApp
    require IndexInitializer

    class << self
      attr_reader :indexes, :colls

      def set_indexes
        init_indexes
      end
    end

    set_indexes

    routes.draw do
      defauls do
        deserializers(payload: SymbolDeserializer.new)
      end
      indexes.each do |index|
        consumer_group index.name do
          index.collections.keys.each do |name|
            topic "indexer_#{name}" do
              cons = Consumer.descendants.first || Consumer
              consumer cons
            end
            index.associations
          end
          index.associations.each do |assoc|
            topic "indexer_#{assoc.coll.name}" do
              cons = Consumer.descendants.first || Consumer
              consumer cons
            end
          end
        end
      end
    end
  end
end
