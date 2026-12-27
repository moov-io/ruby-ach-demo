FROM ruby:4.1.0-slim

WORKDIR /usr/src/app

COPY Gemfile Gemfile.lock ./
RUN gem install bundler -v 2.6.9 && bundle install

COPY . .

ENTRYPOINT ["ruby", "./main.rb"]
