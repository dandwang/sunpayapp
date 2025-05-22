#!/bin/zsh

# 参数检查
if [ $# -ne 2 ]; then
    echo "Usage: $0 <src_file_name> <dst_file_name>"
    exit 1
fi

# 定义变量
SRC_FILE_NAME="$1"
DST_FILE_NAME="$2"

# 执行重命名操作
mv  "./assets/${SRC_FILE_NAME}" "./assets/${DST_FILE_NAME}"
mv  "./assets/2.0x/${SRC_FILE_NAME}" "./assets/2.0x/${DST_FILE_NAME}"
mv  "./assets/3.0x/${SRC_FILE_NAME}" "./assets/3.0x/${DST_FILE_NAME}"

echo "Files renamed successfully."