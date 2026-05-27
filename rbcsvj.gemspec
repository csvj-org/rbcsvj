Gem::Specification.new do |spec|
  spec.name        = "rbcsvj"
  spec.version     = "0.1.0"
  spec.summary     = "Ruby reader/writer for CSVJ files (https://csvj.org)"
  spec.description = "Reader and writer for the CSVJ tabular format, " \
                     "where each value is a JSON literal. See https://csvj.org."
  spec.license     = "MIT"
  spec.authors     = ["csvj-org"]
  spec.homepage    = "https://csvj.org"
  spec.metadata    = {
    "source_code_uri" => "https://github.com/csvj-org/rbcsvj",
    "bug_tracker_uri" => "https://github.com/csvj-org/rbcsvj/issues",
    "changelog_uri"   => "https://github.com/csvj-org/rbcsvj/blob/master/CHANGELOG.md",
  }

  spec.required_ruby_version = ">= 3.2"

  spec.files = [
    "lib/csvj.rb",
    "README.md",
    "LICENSE",
    "CHANGELOG.md",
  ]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "minitest", "~> 5.0"
  spec.add_development_dependency "rake", "~> 13.0"
end
