#!/bin/zsh
python jsons_to_excel.py *.json
python excel_to_jsons.py i18n.xlsx
