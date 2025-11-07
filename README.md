# Swift Bets Scraper

## Summary

- CLI tool that scrapes swiftbets.au races and writes to csv
- Randomly picks a race to make a bit and also stores to csv

## Requirements

- Docker
- Docker host is/appears to be in AUS/NZ

## How to use as a docker image (recommended)

From the /scraper directory

- 'docker build -t scraper ./'
- 'docker compose up'

This will write the csv in the 'data/' folder via a volume

To cleanup afterwards

- 'docker compose stop'
- 'docker compose rm --force'

## TODO

- Add bet performance as 'scraper make-random-bet'
- Remove regex on time, use datetime parsing and objects
- Review long waits for dynamic content, scrolls/click may help
- Perhaps add a makefile to make running easier
- Run in production mode without dev dependencies
