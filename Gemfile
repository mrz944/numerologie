source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '3.2.2'

# Core Rails gems
# gem 'bcrypt', '~> 3.1.7' # Use Active Model has_secure_password
# gem 'kredis' # Use Kredis to get higher-level data types in Redis
gem 'rails', '~> 7.0.7'
gem 'pg', '~> 1.1' # Use postgresql as the database for Active Record
gem 'puma', '~> 5.0' # Use the Puma web server
# gem 'redis', '~> 4.0' # Use Redis adapter to run Action Cable in production
gem 'sprockets-rails' # The original asset pipeline for Rails

# JavaScript and CSS related gems
gem 'importmap-rails' # Use JavaScript with ESM import maps
gem 'turbo-rails' # Hotwire's SPA-like page accelerator
# gem 'sassc-rails' # Use Sass to process CSS
gem 'stimulus-rails' # Hotwire's modest JavaScript framework
gem 'tailwindcss-rails' # Use Tailwind CSS

# Other utility gems
gem 'devise' # Authentication
gem 'jbuilder' # Build JSON APIs with ease
gem 'tzinfo-data', platforms: %i[ mingw mswin x64_mingw jruby ] # Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'bootsnap', require: false # Reduces boot times through caching; required in config/boot.rb
# gem 'image_processing', '~> 1.2' # Use Active Storage variants
gem 'sentry-ruby', '~> 5.10' # Sentry for error tracking
gem 'sentry-rails', '~> 5.10' # Sentry for Rails

group :development, :test do
  gem 'debug', platforms: %i[ mri mingw x64_mingw ] # Debugging with the debug gem
  gem 'rspec-rails', '~> 5.0' # RSpec for testing
end

group :development do
  gem 'web-console' # Use console on exceptions pages
  gem 'dockerfile-rails', '>= 1.5' # Dockerfile for Rails
  # gem 'rack-mini-profiler' # Add speed badges
  # gem 'spring' # Speed up commands on slow machines / big apps
end

group :test do
  gem 'capybara' # Use system testing
  gem 'selenium-webdriver'
  gem 'webdrivers'
end
