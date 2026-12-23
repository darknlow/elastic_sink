class EsIndexer
  module Collection
    class Association < Attribute
      attr_reader :policy

      def policy
        return @policy if @policy
        policy_class = options[:policy].camelize.constantize
        @policy = policy_class.new
      end

      def collection
        policy.collection
      end
    end
  end
end
