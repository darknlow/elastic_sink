require "starman/service/executor"

module ElasticSink
  class Executor < Starman::Service::Executor

    retryables ::Elasticsearch::Transport::Transport::Errors::NotFound
  end
end
