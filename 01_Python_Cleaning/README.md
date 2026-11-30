# 01_Python_Cleaning

The three notebooks that clean the raw files of the DataCo Smart Supply Chain project.
Run them in the order below. Each one has a written walkthrough PDF in its dataset folder.

| # | Notebook | Raw input | Documented output |
|---|----------|-----------|-------------------|
| 1 | `DataCo_Cleaning.ipynb` | `DataCoSupplyChainDataset.csv`, 180,519 rows, 53 columns | 180,519 rows, 46 columns (12 dropped, 5 added) |
| 2 | `Access_Logs_Cleaning.ipynb` | `tokenized_access_logs.csv`, 469,977 rows, 8 columns | 466,728 rows, 13 columns (3,249 duplicate lines removed) |
| 3 | `Description_Cleaning.ipynb` | `DescriptionDataCoSupplyChain.csv`, 52 rows, 2 columns | 58 rows, 6 columns |

Run them in this order. Notebook 3 reads the cleaned orders file that notebook 1 writes, so
notebook 1 has to run first, and both have to use the same folder.

## Setup

Each notebook starts with one line that has to be changed:

```python
BASE_DIR = Path(r"C:\DEPI_Project")     # notebook 1
BASE_DIR = Path(r"C:\Users\LAP TECH\Desktop\DEPI final Project")   # notebooks 2 and 3
```

Those are the authors' own folders. Point `BASE_DIR` at the folder that holds the raw CSV.
The notebook reads the CSV from there and writes its result into a `files` folder inside it.

Requirements:

```
pip install pandas numpy xlsxwriter
```

pandas and numpy do the cleaning, xlsxwriter writes the `.xlsx` output. If xlsxwriter is not
installed the notebooks fall back to openpyxl.

## What each one does

1. **Orders.** The file is not UTF-8, so it is read with `cp1252`. Three rows where the state
   and zip code had shifted into the wrong columns are repaired. Twelve columns that carry
   nothing usable are dropped and five are added (year, month name, day name, shipping delay
   days, and the profit ratio). Country names are translated from Spanish to English and
   accents removed. Empty cells go from 336,209 to 0.
2. **Web access logs.** Duplicate lines are removed, the single `url` column is split into
   product, category and action (view or add_to_cart), and the timestamp is parsed into date,
   year, month, day and hour. Private IP addresses are flagged, not deleted.
3. **Data dictionary.** One missing column is documented and five rows are added for the new
   columns (52 rows before, 58 after), and each column records whether it survived cleaning
   and what happened to it.

## Checks inside the notebooks

Every notebook ends with automatic checks written as assertions, for example that no empty
cells or duplicate rows remain, that the dates parse, that the latitude and longitude are in
range, and that the zip code is five digits. If a check fails, that cell stops the run at
that point instead of writing a bad file. Notebook 3 ends by checking that the dictionary
lists exactly the columns of the cleaned orders file.

## Data

The raw and cleaned files are large (95 MB and 72 MB for the orders table), so they are kept
in Git LFS and also on Google Drive.

Two Drive folders hold them: [Data](https://drive.google.com/drive/folders/1xzZh59-H70qDerSCG8NNFvxMMJ8OMcFD)
has the three original files, and [Data_Cleaned](https://drive.google.com/drive/folders/1NUS_ynmGTVeHw-pR4-xnAVpAqepHrdty)
has the three cleaned CSVs plus the three `.xlsx` tables. The Drive copies of each file are the
quickest way to get them without cloning with LFS:

| Dataset | Raw | Cleaned |
|---------|-----|---------|
| Orders (DataCo supply chain) | [DataCoSupplyChainDataset.csv](https://drive.google.com/file/d/17G7S5U-g4HlhC7T0HIo2IcWm9hJwZdG-/view) | [DataCo_cleaned.csv](https://drive.google.com/file/d/1S8SKBY1UbUrOY5giWqL7AKFhLmKAHnYn/view) |
| Web access logs | [tokenized_access_logs.csv](https://drive.google.com/file/d/16f1xOvFCq0n7Rf7lFdIGO_RWB8Ur7Ob5/view) | [tokenized_access_logs_cleaned.csv](https://drive.google.com/file/d/1aibQ1m2Fg2rmhvaNAmuMt2Feq3JM1k4e/view) |
| Data dictionary | [DescriptionDataCoSupplyChain.csv](https://drive.google.com/file/d/1e2t_TtIXIwz_8exsjPDFS2BlIIf2uZAh/view) | [DataCo_Description_cleaned.csv](https://drive.google.com/file/d/1-CdPZVfsToURCreSpDrHgiN0Un2PAK3L/view) |

The notebooks save the cleaned tables as `.xlsx` in the `files` folder. The same tables are on
Drive as spreadsheets: [DataCo_cleaned.xlsx](https://docs.google.com/spreadsheets/d/11UJ2bBBzKc-Y8vnl2LaX2DntLwCbspp4/edit),
[tokenized_access_logs_cleaned.xlsx](https://docs.google.com/spreadsheets/d/1WD34tuIFEaIN0WfBe4jb5G2z-iUeycvm/edit),
[DataCo_Description_cleaned.xlsx](https://docs.google.com/spreadsheets/d/1nPYAlaz-BoOpmpFU_lguCqDUIsrUD6x6/edit).

## Where the cleaned data goes next

`02_python_processing` -> `03_sql_database` -> `04_PowerBI_Dashboard` -> `05_Interactive_Web_App`.
The numbers used in the report, the SQL views and the web app are all built on the cleaned
tables above.

## Source

The orders dataset is the public DataCo Smart Supply Chain dataset: Constante, F., Silva, F.,
Pereira, A. (2019). *DataCo Smart Supply Chain for Big Data Analysis*. Mendeley Data,
Version 5. DOI 10.17632/8gx2fvg2k6.5.
