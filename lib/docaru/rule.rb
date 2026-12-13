# frozen_string_literal: true

require "yaml"
require "date"

module Docaru
  # One rule file, plus the resolution of its per-origin overrides.
  class Rule
    # @!attribute [r] data
    #   @return [Hash{String => Object}] the parsed YAML, dates normalised to ISO strings
    # @!attribute [r] path
    #   @return [String, nil] the file it was loaded from, if any
    attr_reader :data, :path

    # @param data [Hash{String => Object}] rule fields as the schema names them
    # @param path [String, nil] source file, used for error messages and "correct this page" links
    def initialize(data, path: nil)
      @data = data
      @path = path
    end

    # Reads one rule file with +YAML.safe_load+ (only +Date+ permitted, no aliases).
    #
    # @param path [String] path to a +rules/<cc>/<kind>.yml+ file
    # @return [Rule]
    # @raise [Psych::Exception] when the file is not valid YAML or uses a
    #   disallowed class or an alias
    # @raise [SystemCallError] when the file cannot be read
    def self.load(path)
      raw = YAML.safe_load(File.read(path, encoding: "UTF-8"), permitted_classes: [Date], aliases: false)
      new(normalise(raw), path: path)
    end

    # Psych turns an unquoted 2026-01-31 into a Date. Contributors should not have
    # to know that, so dates are accepted either way and normalised to ISO strings
    # before the schema ever sees them.
    #
    # @param node [Object] any parsed YAML node; walked recursively
    # @return [Object] the same shape, with every +Date+ replaced by a +"YYYY-MM-DD"+ String
    def self.normalise(node)
      case node
      when Date then node.strftime("%Y-%m-%d")
      when Hash then node.transform_values { |v| normalise(v) }
      when Array then node.map { |v| normalise(v) }
      else node
      end
    end

    # @return [String] ISO 3166-1 alpha-2 code of the issuing country
    def country_code = data["country_code"]
    # @return [String] one of the schema's closed +document_kind+ enum
    def document_kind = data["document_kind"]
    # @return [String] human-readable document name
    def title = data["title"]
    # @return [String] +"draft"+ or +"verified"+, as written in the file
    def status = data["status"]
    # @return [String] e.g. +"np-passport"+: lowercased country code and kind, dashed
    def slug = "#{country_code.downcase}-#{document_kind.tr("_", "-")}"
    # @return [Array<String>] sorted alpha-2 codes that have an +abroad_overrides+ entry
    def origins = (data["abroad_overrides"] || {}).keys.sort

    # Every context this rule can be rendered for: applying at home, plus each
    # origin country an override describes. Each is one playbook page.
    #
    # @return [Array<String>] {Context::DOMESTIC} followed by {#origins}
    def contexts = [Context::DOMESTIC, *origins]

    # Views this rule from one place, with that origin's overrides applied.
    #
    # @param context [String] {Context::DOMESTIC} or an origin's alpha-2 code.
    #   A code with no override resolves to the base rule's abroad timings.
    # @return [Resolved]
    # @example
    #   rule = Docaru::Rule.load("rules/np/passport.yml")
    #   rule.resolve("GB").label              # => "from GB"
    #   rule.resolve(Docaru::Rule::Context::DOMESTIC).domestic? # => true
    def resolve(context)
      Resolved.new(self, context)
    end

    # Names for the contexts a rule can be resolved in.
    module Context
      DOMESTIC = "domestic"
    end

    # A rule viewed from one place. Overrides win field by field; anything the
    # override is silent about falls back to the base rule.
    class Resolved
      # @!attribute [r] rule
      #   @return [Rule] the base rule
      # @!attribute [r] context
      #   @return [String] {Context::DOMESTIC} or an origin's alpha-2 code
      attr_reader :rule, :context

      # @param rule [Rule]
      # @param context [String] {Context::DOMESTIC} or an origin's alpha-2 code
      def initialize(rule, context)
        @rule = rule
        @context = context
        @override = context == Context::DOMESTIC ? {} : (rule.data["abroad_overrides"] || {}).fetch(context, {})
      end

      # @return [Boolean] whether this is the apply-at-home view
      def domestic? = context == Context::DOMESTIC

      # Processing time for this context: the override's, else the base rule's
      # domestic or abroad figure, else the domestic figure.
      #
      # @return [Hash{String => Integer}, nil] +"typical"+ and +"worst_case"+ days
      def processing
        @override["processing_days"] ||
          (domestic? ? rule.data["processing_days_domestic"] : rule.data["processing_days_abroad"]) ||
          rule.data["processing_days_domestic"]
      end

      # @return [Hash{String => Object}, nil] +amount+, +currency+ and optional
      #   +expedited_amount+ and +note+
      def cost = @override["cost"] || rule.data["cost"]
      # @return [String] the issuing authority's URL for this context
      def authority_url = @override["authority_url"] || rule.data["authority_url"]

      # @return [Boolean, nil] the override's value if it sets one, else the base rule's
      def appointment_required?
        @override.fetch("appointment_required", rule.data["appointment_required"])
      end

      # Base requirements followed by any the override adds.
      #
      # @return [Array<Hash{String => Object}>] items with +item+ and optional
      #   +obtain_lead_days+, +optional+, +detail+ and +satisfied_by+
      def required_documents
        rule.data.fetch("required_documents", []) + @override.fetch("additional_documents", [])
      end

      # An override cannot be more trustworthy than the base rule it inherits from:
      # a verified base with an unchecked branch is still unchecked here.
      #
      # @return [String] +"draft"+ or +"verified"+
      def status
        [rule.status, @override["status"] || rule.status].include?("draft") ? "draft" : "verified"
      end

      # @return [String, nil] ISO date of the last verification
      def verified_on = @override["verified_on"] || rule.data["verified_on"]
      # @return [String, nil] who verified it
      def verified_by = @override["verified_by"] || rule.data["verified_by"]
      # @return [Boolean] whether every rendering surface must show the unverified warning
      def draft? = status == "draft"

      # @return [Array<String>] base and override source URLs, de-duplicated
      def source_urls
        (Array(rule.data["source_urls"]) + Array(@override["source_urls"])).uniq
      end

      # @return [Array<String>] base then override notes, blanks dropped
      def notes
        [rule.data["notes"], @override["notes"]].compact.reject(&:empty?)
      end

      # @return [Integer] safety margin in days; 14 when the rule does not set one
      def buffer_days = rule.data.fetch("buffer_days", 14)
      # @return [Integer] earliest application, in days before expiry
      def window_opens_days_before = rule.data["window_opens_days_before"]
      # @return [Integer] latest application, in days before expiry; negative means a grace period after it
      def window_closes_days_before = rule.data["window_closes_days_before"]

      # Grace after expiry during which this still counts as a renewal.
      #
      # @return [Integer] days after expiry, 0 when there is no grace
      def grace_days
        closes = window_closes_days_before
        closes.negative? ? -closes : 0
      end

      # The prerequisite that sets the pace. Optional items are excluded from the
      # headline number and surfaced separately, because they apply to some
      # applicants and not others.
      #
      # @return [Hash{String => Object}, nil] the mandatory requirement with the
      #   largest positive +obtain_lead_days+, or nil if none has one
      def slowest_prerequisite
        required_documents
          .reject { |d| d["optional"] }
          .select { |d| d["obtain_lead_days"].to_i.positive? }
          .max_by { |d| d["obtain_lead_days"] }
      end

      # Optional requirements with a lead time, slowest first.
      #
      # @return [Array<Hash{String => Object}>]
      def conditional_prerequisites
        required_documents
          .select { |d| d["optional"] && d["obtain_lead_days"].to_i.positive? }
          .sort_by { |d| -d["obtain_lead_days"] }
      end

      # @return [Integer] {#slowest_prerequisite}'s +obtain_lead_days+, or 0
      def prerequisite_lead_days = slowest_prerequisite&.fetch("obtain_lead_days").to_i

      # Requirements that are themselves dated documents in the dataset. These
      # are the edges of the dependency graph, and the reason a renewal can be
      # blocked by a deadline nobody was watching.
      #
      # @return [Array<Hash{Symbol => Object}>] +:requirement+ (the requirement
      #   Hash), +:country_code+ and +:document_kind+ of the rule that satisfies it
      def prerequisite_rules
        required_documents.filter_map do |doc|
          ref = doc["satisfied_by"]
          next unless ref

          { requirement: doc, country_code: ref["country_code"], document_kind: ref["document_kind"] }
        end
      end

      # @return [Timeline] the start-by calculation for this view
      def timeline = Timeline.new(self)

      # @return [String] +"in NP"+ at home, +"from GB"+ abroad (codes, not names)
      def label
        domestic? ? "in #{rule.country_code}" : "from #{context}"
      end
    end
  end
end
