import os
import subprocess
import sys
from pathlib import Path


VALID = '\033[92m'
ERROR = '\033[91m'
RESET = '\033[0m'


def run_all_generators():
    # Get the directory of the scripts
    scripts_dir = Path("CSV/scripts")

    # Ensure the output directory exists
    output_dir = Path("CSV/output")
    output_dir.mkdir(parents=True, exist_ok=True)

    # Get all Python files in the scripts directory
    python_files = [f for f in scripts_dir.glob("*.py") if f.is_file()]

    print(f"Found {len(python_files)} Python generator scripts.")

    # Sort the files to ensure consistent execution order
    python_files.sort()
    if "generate_user_matches.py" in [f.name for f in python_files]:
        # Ensure generate_user_matches.py runs last
        python_files.remove(scripts_dir / "generate_user_matches.py")
        python_files.append(scripts_dir / "generate_user_matches.py")

    # Run each generator script
    for script_file in python_files:
        print(f"Running {script_file.name}...")
        try:
            # Change to the scripts directory to ensure relative paths work properly
            original_dir = os.getcwd()
            os.chdir(scripts_dir)

            # Run the script
            result = subprocess.run([sys.executable, script_file.name],
                                    capture_output=True, text=True, check=True)

            # Return to the original directory
            os.chdir(original_dir)

            print(f"{VALID}✓ Successfully executed {script_file.name}{RESET}")
            if result.stdout:
                print(f"   Output: {result.stdout.strip()}")
        except subprocess.CalledProcessError as e:
            print(f"{ERROR}✗ Error executing {script_file.name}: {e}{RESET}")
            if e.stdout:
                print(f"   Stdout: {e.stdout.strip()}")
            if e.stderr:
                print(f"   Stderr: {e.stderr.strip()}")
        except Exception as e:
            print(f"{ERROR}✗ Unexpected error with {script_file.name}: {str(e)}{RESET}")

    print("\nAll generator scripts have been executed.")
    print(f"Generated data files can be found in: {output_dir.absolute()}")


if __name__ == "__main__":
    run_all_generators()
