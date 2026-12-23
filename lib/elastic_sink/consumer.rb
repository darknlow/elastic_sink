require "starafka/consumer"

module ElasticSink
  class Consumer < Starafka::Consumer
    dlq_topic Conf.get_dlq_topic

    executor Executor
    fatal_error Starman::Service::FatalError

    def consume
      index = topic.group_id

      messages.each do |msg|
        domain = msg.headers["domain"]&.to_sym || :default
        data = msg.payload
        executor_ins.call(domain, "change_comnsume", index)
      rescue fatal_error => e
        send_to_dlq(msg)
      ensure
        mark_as_consumed(msg)
      end
    end
  end
end
