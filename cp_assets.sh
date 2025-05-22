#!/bin/zsh

# 参数检查
if [ $# -lt 3 ]; then
    echo "Usage: $0 <SRC_DIR> <SRC_FILE_BASE_NAME> <DST_FILE_BASE_NAME> <EXT_NAME>"
    exit 1
fi

# 定义变量
SRC_DIR="$1"
SRC_FILE_BASE_NAME="$2"
DST_FILE_BASE_NAME="$3"
EXT_NAME="${4:-png}"
DST_DIR="./assets"

# 检查源文件是否存在
for suffix in "" "@2x" "@3x"; do
    if [[ ! -f "${SRC_DIR}/${SRC_FILE_BASE_NAME}${suffix}.${EXT_NAME}" ]]; then
        echo "Error: ${SRC_DIR}/${SRC_FILE_BASE_NAME}${suffix}.${EXT_NAME} does not exist."
        exit 1
    fi
done

# 执行复制操作
cp "${SRC_DIR}/${SRC_FILE_BASE_NAME}.${EXT_NAME}"     "${DST_DIR}/${DST_FILE_BASE_NAME}.${EXT_NAME}"
cp "${SRC_DIR}/${SRC_FILE_BASE_NAME}@2x.${EXT_NAME}"  "${DST_DIR}/2.0x/${DST_FILE_BASE_NAME}.${EXT_NAME}"
cp "${SRC_DIR}/${SRC_FILE_BASE_NAME}@3x.${EXT_NAME}"  "${DST_DIR}/3.0x/${DST_FILE_BASE_NAME}.${EXT_NAME}"

echo "Files copied successfully."