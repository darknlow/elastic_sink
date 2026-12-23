module ElasticSink
  class EnrichPolicy
    include Starman::Configurable

    key_attr :index
    key_attr :fields
    list_attr :field
    key_attr :target_field

    def value
    end
  end
end
