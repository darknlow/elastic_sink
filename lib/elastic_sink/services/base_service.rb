module ElasticSink
  class BaseService < Starman::Service::Base
    include IndexInitializer

    base_service true
    custom_domain :default

    attr_accessor :indexes, :colls, :refs, :data_obj

    def initialize
      init_indexes
      init_colls
      init_references
      version_check
      @data_obj = Data.new
    end

    # name = #{read_alias}.#{version}.#{created_at}
    def version_check
      indexes.each do |ind|
        remote_version = ind.name.slice(",")[1]
        raise IndexVersionError unless remote_version == ind.version
      end
    end
  end
end
