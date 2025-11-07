#!/bin/sh

if [ "$ENVIRONMENT" = "production" ]; then
    echo "Running in production mode"
    exec poetry run scraper write-races-csv
elif [ "$ENVIRONMENT" = "development" ]; then
    echo "Running in development mode"
    # exec poetry run scraper write-races-csv
    exec bash
else
    echo "ENVIRONMENT variable is not set"
fi
