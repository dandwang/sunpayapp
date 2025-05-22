#!/bin/zsh

# 参数检查
if [ $# -ne 1 ]; then
    echo "Usage: $0 <file_name>"
    exit 1
fi

# 定义变量
FILE_NAME="$1"

# 执行复制操作
rm  "./assets/${FILE_NAME}"
rm  "./assets/2.0x/${FILE_NAME}"
rm  "./assets/3.0x/${FILE_NAME}"

echo "Files deleted successfully."