# frozen_string_literal: true

require_relative "rule"
require_relative "timeline"
require_relative "countries"
require_relative "schema_validator"

# The public renewal-rule dataset and its plain-Ruby toolchain: no gems, no network.
module Docaru
  # Repository root, derived from this file's location. See {Dataset.rules_dir}
  # for why the rules directory itself can be pointed elsewhere.
  ROOT = File.expand_path("../..", __dir__)

  # The whole public plane: every rule file, loaded once.
  class Dataset
    # @!attribute [r] rules
    #   @return [Array<Rule>] every rule file that parsed, in path order
    # @!attribute [r] load_errors
    #   @return [Array<Array(String, String)>] +[path, message]+ for each file that did not parse
    attr_reader :rules, :load_errors

    # Overridable so a deployed image can ship the rules anywhere it likes —
    # the self-hosted container puts them beside the app rather than one
    # directory up from it.
    #
    # @return [String] +ENV["DOCARU_RULES_DIR"]+ if set, else +rules/+ under {ROOT}
    def self.rules_dir
      ENV.fetch("DOCARU_RULES_DIR") { File.join(ROOT, "rules") }
    end

    # Loads every +**/*.yml+ under +dir+, sorted by path. A file that is not
    # valid YAML is recorded in {#load_errors} rather than raised, so one bad
    # file cannot hide the rest.
    #
    # @param dir [String] directory to glob for rule files
    # @return [Dataset]
    # @example Load the dataset and walk its playbooks
    #   dataset = Docaru::Dataset.load
    #   dataset.load_errors # => []
    #   dataset.playbooks.each { |resolved| puts "#{resolved.rule.slug} #{resolved.label}" }
    def self.load(dir = rules_dir)
      rules = []
      errors = []

      Dir.glob(File.join(dir, "**", "*.yml")).sort.each do |path|
        rules << Rule.load(path)
      rescue Psych::Exception => e
        errors << [path, "not valid YAML: #{e.message}"]
      end

      new(rules, errors)
    end

    # @param rules [Array<Rule>]
    # @param load_errors [Array<Array(String, String)>] +[path, message]+ pairs
    def initialize(rules, load_errors = [])
      @rules = rules
      @load_errors = load_errors
    end

    # Every country that has at least one rule.
    # @return [Array<String>] ISO 3166-1 alpha-2 codes, unique and sorted
    def countries = rules.map(&:country_code).uniq.sort
    # Iterates the rules.
    # @yieldparam rule [Rule]
    # @return [Array<Rule>, Enumerator] the rules, or an Enumerator without a block
    def each(&) = rules.each(&)

    # Every (rule, context) pair — one playbook page each. This is the unit that
    # both the reader and the search engine care about: nobody searches for
    # "Nepali passport renewal", they search for "from the UK".
    #
    # @return [Array<Rule::Resolved>] each rule resolved for every one of its {Rule#contexts}
    def playbooks
      rules.flat_map { |rule| rule.contexts.map { |ctx| rule.resolve(ctx) } }
    end
  end
end
