require "starman/configurable"
require "active_support/inflector"

module ElasticSink
  class Index
    include Starman::Configurable
    include Actions

    attr_reader :colls, :factory, :repo, :assocs, :data_coll, :data_doc, :data_descr, :built_ts, :write_alias
    attr_accessor :state

    list_attr :collection, list: :collections
    key_attr :root
    key_attr :version, default: 1

    def initialize
      @factory = Factory.new(self)
      @repo = Repository.new(self)
      init_collections
      init_associations
    end

    def domain
      @domain ||= self.class.name.doconstantize.split(":").last.underscore
    end

    def name
      @name ||= repo.aliases.keys.first
    end

    def build_name(created_at)
      "#{read_alias}.#{version}.#{created_at}"
    end

    def read_alias
      @read_alias ||= "#{domain}_#{self.class.name.tableize}"
    end

    def staging_alias
      @staging_alias ||= "#{read_alias}-staging"
    end

    # Check for both multiple collection definitions
    # and a single one_to_many collection.
    def combined?
      conf.list.size > 1 ||
        collections.values.first.one_to_many
    end

    private

    def init_collections
      @collections = {}
      conf.list.each do |c|
        name = c[:args].first
        @collections[name] = Class.new(Collection) do
          instance_exec(&c[:body])
          instance_exec(&conf.root[:body]) if combined?
        end.new(name)
      end
      set_unique_attributes
    end

    def init_associations
      @associations = collections.map(&:associations).flatten
    end

    def set_unique_attributes
      collections.each do |c|
        c.set_unique_attributes(collections)
      end
    end
  end
end
