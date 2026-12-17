# Problem 2: Bash Scripts

Two Bash scripts for the AccuKnox DevOps Trainee assessment. Run both from the main folder of this repo.

| Script | Objective | What it does |
|---|---|---|
| [`backup.sh`](backup.sh) | Automated Backup | Backs up a folder to AWS S3 and reports success or failure |
| [`app_health_checker.sh`](app_health_checker.sh) | Application Health Checker | Checks a URL and tells if the app is UP or DOWN |

---

## 1. Backup to S3

**Usage**

```bash
./problem2-scripts/backup.sh <folder> <bucket-name>
./problem2-scripts/backup.sh k8s arslan-demo-bucket
```

**What it does**

1. Checks that the folder exists.
2. Compresses it into a `.tar.gz` file named with the date and time.
3. Uploads the file to the S3 bucket.
4. Prints **SUCCESS** or **FAILED** and saves the same line in `backup.log`.

**Requirements:** AWS CLI, and permission to write to the bucket. I used an IAM role on the EC2 instance, so no keys are stored in the script.

**Proof:** a successful backup, the files in the bucket, and a failed backup to a bucket that does not exist.

![Backup script](../screenshots/06-backup.png)

---

## 2. Application Health Checker

**Usage**

```bash
./problem2-scripts/app_health_checker.sh <url>
./problem2-scripts/app_health_checker.sh https://wisecow.local
```

If no URL is given, it checks `http://localhost:4499`.

**What it does**

1. Sends a request with `curl` and reads only the HTTP status code.
2. Status `200` means **UP**. Anything else means **DOWN** (404, 500, 503, or `000` when there is no reply).
3. Prints the result with the time and saves it in `health_check.log`.
4. Exits with `0` when UP and `1` when DOWN, so other tools can use the result.

**Proof:** the Wisecow app UP, then DOWN after I scaled it to 0 pods.

![Health checker](../screenshots/07-health-check.png)
