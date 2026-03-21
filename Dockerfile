FROM ruby:3.2.3

# Instalujemy zależności pod PostgreSQL i Node.js
RUN apt-get update -qq && apt-get install -y build-essential libpq-dev nodejs

WORKDIR /app

# Instalujemy bundlera i szynszyle (rails)
COPY Gemfile Gemfile.lock ./
RUN gem install bundler && bundle install

COPY . .

# Skrypt startowy
EXPOSE 3000
CMD ["rails", "server", "-b", "0.0.0.0"]