#!/bin/bash
# Backup script - takes a backup of a folder and uploads it to AWS S3
# Usage: ./backup.sh <folder> <bucket-name>

SOURCE_DIR=$1
BUCKET=$2

if [ -z "$SOURCE_DIR" ] || [ -z "$BUCKET" ]; then
    echo "Usage: ./backup.sh <folder> <bucket-name>"
    exit 1
fi

if [ ! -d "$SOURCE_DIR" ]; then
    echo "Folder $SOURCE_DIR does not exist"
    exit 1
fi

DATE=$(date +%Y-%m-%d_%H-%M-%S)
BACKUP_FILE="backup_$DATE.tar.gz"
LOG_FILE="backup.log"

echo "Starting backup of $SOURCE_DIR"

# make a compressed file of the folder
tar -czf /tmp/$BACKUP_FILE $SOURCE_DIR
if [ $? -ne 0 ]; then
    echo "$DATE - FAILED: could not create the backup file" | tee -a $LOG_FILE
    exit 1
fi

# upload the file to s3
aws s3 cp /tmp/$BACKUP_FILE s3://$BUCKET/
if [ $? -ne 0 ]; then
    echo "$DATE - FAILED: could not upload $BACKUP_FILE to s3://$BUCKET" | tee -a $LOG_FILE
    rm /tmp/$BACKUP_FILE
    exit 1
fi

# delete the local file, it is already on s3
rm /tmp/$BACKUP_FILE

echo "$DATE - SUCCESS: $SOURCE_DIR backed up to s3://$BUCKET/$BACKUP_FILE" | tee -a $LOG_FILE
