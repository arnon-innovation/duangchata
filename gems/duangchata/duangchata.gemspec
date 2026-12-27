require_relative "lib/duangchata/version"

Gem::Specification.new do |spec|
  spec.name = "duangchata"
  spec.version = Duangchata::VERSION
  spec.authors = [ "Arnon Hongklay" ]
  spec.summary = "Birth charts in plain Ruby: Western, Thai and Chinese astrology, and Human Design"
  spec.description = "Casts Western, Thai, BaZi, Zi Wei Dou Shu, Human Design and Gene Keys charts from a birth time and place. " \
                     "Computes its own planetary positions for 1900-2100, with no dependencies. " \
                     "Also gives simple Thai fortune readings and builds PromptPay QR payloads."
  spec.homepage = "https://github.com/arnon-innovation/duangchata"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.3"

  spec.files = Dir.chdir(__dir__) { Dir["lib/**/*.rb", "README.md", "LICENSE", "THIRD_PARTY_NOTICES.md"] }

  # Not published yet: this host does not exist, so `gem push` cannot release it by accident.
  spec.metadata["allowed_push_host"] = "https://unpublished.invalid"
  spec.metadata["rubygems_mfa_required"] = "true"
end
