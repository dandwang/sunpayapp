# lanton

### Build app for specified ENV

```shell
./build.sh apk|ipa dev[default]|uat|prod
```

### convert excel file to json files or vice versa
```shell
# create python virtual environment once
python3 -m venv .venv
# activate python virtual environment
source .venv/bin/activate
# install dependencies once
python -m pip install pandas openpyxl
# goto working directory
cd lib/i18n
# genertate xx.i18n.json files from i18n.xlsx file
python excel_to_jsons.py i18n.xlsx
# generate i18n.xlsx file from xx.i18n.json files
python jsons_to_excel.py *.json
# exit python virtual environment
deactivate
```

