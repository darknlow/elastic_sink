# A single Rebuild node for the entire cluster. The stream_version 
# is provided by the chstreamer, not retrieved directly from Redis.
module ElasticSink
  class RebuildJob
    include IndexInitializer

    attr_reader :indexes, :index

    def initialize
      init_indexes
    end

    def rebuild_all(force=false)
      indexes.each do |index|
        rebuild_single(index, force)
      end
    end

    def rebuild_single(index, force=false)
      @index = index
      rebuild force
    end

    private

    def rebuild(force=false)
      return true unless force || !index_exists?
      @index = index
      setup
      copy_data
      EsAdmin.update_aliases index
      update_aliases
      # No need to delete old group, it is automatically deleted
      # by Kafka due to inactivity.
    end

    def setup
      if has_staging_alias
        EsAdmin.delete index.staging_alias
        KafkaAdmin.reset_offsets index
      end
      EsAdmin.create index
      KafkaConnector.create_topics index
      KafkaAdmin.add_group index
    end

    def index_exists?
      !has_staging_alias?
    rescue IndexNotFoundError
      false
    end

    def copy_data
      index.collections.each do |coll|
	coll.repo.get_all.each do |batch|
          built = index.build_many(coll, batch)
          index.repo.insert_many result # use staging_alias
	end
      end
    end

    # Raises IndexNotFound
    def has_staging_alias?
      index.repo.aliases.include? index.staging_alias
    end
  end
end
