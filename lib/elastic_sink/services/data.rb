module ElasticSink
  class Data
    attr_accessor :index
    attr_reader :data, :coll_name, :doc, :id

    def initialize(service)
      @service = service
    end

    def set_state(data)
      @data = data
      @doc = data[:doc]
      @id = doc[:id]
      @coll_name = data[:collection]
    end

    def coll
      index[coll_name]
    end

    def key
      data.coll.key
    end
  end
end
