from mhi.pscad.utilities.file import File #This is a licence you need from Maitoba Hydro International (owners of PSCAD)
import os
import glob

#The code will parse through all the subfolder in the directory for all .out files that it can find
parent_folder = r"C:\Users\Folder"

for root, dirs, files in os.walk(parent_folder):
    out_files = glob.glob(os.path.join(root, "*.out"))
    inf_files = glob.glob(os.path.join(root, "*.inf"))

    if not out_files or not inf_files:
        continue

    # Expected CSV names from OUT names
    expected_csvs = [
        os.path.splitext(os.path.basename(f))[0] + ".csv"
        for f in out_files
    ]

    # Skip folder if any matching CSV already exists
    existing_csvs = [
        csv_name for csv_name in expected_csvs
        if os.path.exists(os.path.join(root, csv_name))
    ]

    if existing_csvs:
        print(f"\nSkipping folder (CSV already exists): {root}")
        for name in existing_csvs:
            print(f"  Existing: {name}")
        continue

    print(f"\nProcessing: {root}")

    for f in out_files:
        out_name = os.path.basename(f)
        csv_name = os.path.splitext(out_name)[0] + ".csv"

        File.convert_out_to_csv(root, out_name, csv_name)
        print(f"  {out_name} -> {csv_name}")

print("\nAll done.")