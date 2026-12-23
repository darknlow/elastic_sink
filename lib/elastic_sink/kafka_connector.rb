module ElasticSink
  class KafkaConnector
    class << self
      attr_reader :client

      init_client

      def init_client
        @client = Client.new
      end

      def create_topics(index)
        topics = []
        index.collections.each do |coll|
          topic << KafkaConnector.new_conf(topic: coll.name, match: coll)
        end
        index.associations.each do |assoc|
          topic << KafkaConnector.new_conf(topic: assoc.name, match: assoc)
        end
      end

      def delete_topics(index)
      end
    end

    class Client
      attr_reader :uri, :http

      def initialize
        @uri = URI(ENV['KAFKA_CONNECTOR_URI'])
        @http = Net::HTTP.new(uri.host, uri.port)
      end

      def send(body)
        request = Net::HTTP::Post.new(uri.path, 'Content-Type' => 'application/json')
        body.merge!(
          config: {
            'connector.class' => 'com.mongodb.kafka.connect.MongoSourceConnector',
            'connection.uri'  => ENV.fetch('MONGODB_URI'),
            'database'        => 'shop',
          }
        )
        request.body = body.to_json
        http.request(request)
      end
    end
  end
end
