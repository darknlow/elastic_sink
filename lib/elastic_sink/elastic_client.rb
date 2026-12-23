module ElasticSink
  class ElasticClient
    attr_reader :client

    def initialize
      @client = Elasticsearch::Client.new(url: ENV["ELASTIC_URL"])
    end
  end
end
