module ElasticSink
  class ChangeConsumerService < BaseService
    def call(data)
      data_obj.set_state(data)
      name = data[:index]
      index = indexes[data[:index]]
      if index.collections[data_obj.coll_name]
        return index.send(data[:action], data_obj)
      end
      index.update_references data_obj
    end
  end
end
