module ElasticSink
  module IndexInitializer
    def init_indexes
      @indexes = {}
      Index.subclasses.each do |ind|
        index = ind.new
        @indexes[ind.read_alias] = ind
      end
    end

    # Multiple collections for multiple views (api / cms etc.)
    # or a collection mapping to multiple indexes.
    def init_colls
      @colls = {}
      indexes.each do |index|
        index.collections.keys.each do |name|
          (@colls[name] ||= []) << index
        end
      end
    end

    def init_references
      @refs = {}
      indexes.each do |index|
        index.collections.map(&:associations).each do |assoc|
          name = assoc.collection.name
          (@refs[name] ||= []) << index
        end
      end
    end
  end
end
