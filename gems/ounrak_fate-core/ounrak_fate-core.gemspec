require_relative "lib/ounrak_fate/core/version"

Gem::Specification.new do |spec|
  spec.name = "ounrak_fate-core"
  spec.version = OunrakFate::Core::VERSION
  spec.authors = [ "Arnon Hongklay" ]
  spec.summary = "Fortune readings, Western, Thai and Chinese astrology, Human Design and PromptPay QR payloads, without Rails"
  spec.homepage = "https://github.com/arnon-innovation/fate"
  spec.required_ruby_version = ">= 3.3"

  spec.files = Dir.chdir(__dir__) { Dir["lib/**/*.rb", "README.md"] }

  # Not published yet: this host does not exist, so `gem push` cannot release it by accident.
  spec.metadata["allowed_push_host"] = "https://unpublished.invalid"
  spec.metadata["rubygems_mfa_required"] = "true"
end
