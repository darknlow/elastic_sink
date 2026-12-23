module ElasticSink
  class DeleteInactiveTopicsJob
    def call
      active = KafkaConnector.get_conf.get_topics
      all = collections.concat(associations)
      invalid = active - all
      invalid.each do |inv|
        KafkaConnector.delete_conf(inv)
      end
    end
  end
end
