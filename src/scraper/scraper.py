import click
import os
import pandas as pd
import bs4 as bs
import re
import time
from selenium.webdriver import Chrome
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.remote.remote_connection import LOGGER, logging
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.common.exceptions import TimeoutException


@click.group()
def cli():
    """A CLI tool to scrape betting data and automate bets"""
    pass


@cli.command()
def write_races_csv():

    daily_dfs = []
    target_days = ["", "tomorrow"]
    base_url = "https://swiftbet.com.au/racing/"
    for day in target_days:
        raw_html = parse_to_html(base_url + day)
        daily_dfs.append(build_daily_df_races_data(raw_html, day))

    df_races_data = pd.concat(daily_dfs, ignore_index=True)

    os.makedirs("data", exist_ok=True)

    df_races_data.to_csv("data/df_race_data.csv", index=False)


def parse_to_html(url) -> str:
    chrome_options = Options()
    with Chrome(options=chrome_options) as browser:
        # very long timeout needed for this webpage
        max_retries = 3
        retries = 0
        browser.set_page_load_timeout(10)

        while retries < max_retries:
            try:
                browser.get(url)
                wait = WebDriverWait(browser, 10)
                wait.until(
                    EC.presence_of_element_located(
                        (
                            By.CSS_SELECTOR,
                            "div.bg-core-primary.border-border-primary.sticky.left-0.z-\\[2\\].flex.w-\\[8rem\\].flex-col.justify-center.border-r.px-4.text-xs, a",
                        )
                    )
                )
                break
            except TimeoutException:
                retries += 1
            # browser.execute_script("window.scrollTo(0, document.body.scrollHeight);")
        html = browser.page_source
    return html


def build_daily_df_races_data(raw_html, day) -> pd.DataFrame:

    df_races_data = pd.DataFrame(
        columns=["day", "location", "approx_time", "race_no", "link"]
    )

    soup = bs.BeautifulSoup(raw_html, "html.parser")
    grids = soup.find_all("div", class_="relative grid")

    # convert day
    if day == "":
        day = "today"

    for grid in grids:
        tracks_and_races = grid.select(
            "div.bg-core-primary.border-border-primary.sticky.left-0.z-\\[2\\].flex.w-\\[8rem\\].flex-col.justify-center.border-r.px-4.text-xs, a"
        )
        hr_regex = "^([01]?[0-9]|2[0-3]):[0-5][0-9]$"
        base_url = "https://swiftbet.com.au"
        race_no = 0
        track = ""
        for element in tracks_and_races:
            race_no += 1
            if element.name == "div":
                track = element.get_text()
                race_no = 0
            elif re.match(hr_regex, element.get_text()):
                time = element.get_text()
                link = base_url + element.get("href")
                new_row = {
                    "day": day,
                    "location": track,
                    "approx_time": time,
                    "race_no": race_no,
                    "link": link,
                }
                print(time)
                df_races_data = df_races_data._append(new_row, ignore_index=True)

    return df_races_data


@cli.command()
def make_random_bet():
    pass


if __name__ == "__main__":
    try:
        cli()
    except Exception as err:
        print(f"Unexpected {err=}, {type(err)=}")
        raise
