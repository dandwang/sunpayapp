import os
import json
import pandas as pd
from collections import defaultdict

def extract_leaf_keys(data, separator, parent_key=''):
    """
    递归提取JSON中的所有叶子节点键路径
    :param data: 当前处理的字典数据
    :param parent_key: 父级键路径
    :param separator: 键分隔符
    :return: 所有叶子节点的键路径列表
    """
    keys = []
    for k, v in data.items():
        current_key = f"{parent_key}{separator}{k}" if parent_key else k
        if isinstance(v, dict):
            # 如果是字典类型，继续递归
            keys.extend(extract_leaf_keys(v, separator, current_key))
        else:
            # 叶子节点，添加到列表
            keys.append(current_key)
    return keys

def get_value_by_path(data, key_path, separator):
    """
    根据键路径获取JSON中的值
    :param data: JSON字典数据
    :param key_path: 使用分隔符连接的键路径
    :param separator: 分隔符
    :return: 对应的值（如果存在），否则返回None
    """
    keys = key_path.split(separator)
    current = data
    for key in keys:
        if isinstance(current, dict) and key in current:
            current = current[key]
        else:
            return None
    return current if not isinstance(current, dict) else None

def jsons_to_excel(input_files, output_file='i18n.xlsx', key_separator='.'):
    """
    将多个JSON文件合并到Excel文件
    :param input_files: JSON文件路径列表
    :param output_file: 输出Excel路径
    :param key_separator: 键路径分隔符
    """
    # 读取所有JSON数据并提取语言代码
    all_data = {}
    lang_codes = []
    
    for file_path in input_files:
        # 从文件名提取语言代码（假设文件名为 [lang].i18n.json）
        lang = file_path.split(os.extsep)[0]
        lang_codes.append(lang)
        
        with open(file_path, 'r', encoding='utf-8') as f:
            all_data[lang] = json.load(f)
    
    # 收集所有可能的键路径（去重）
    all_keys = set()
    for data in all_data.values():
        all_keys.update(extract_leaf_keys(data, key_separator))
    sorted_keys = sorted(all_keys)
    
    # 构建表格数据
    table_data = []
    for key in sorted_keys:
        row = {'key': key}
        for lang in lang_codes:
            value = get_value_by_path(all_data[lang], key, key_separator)
            row[lang] = value if value is not None else ''
        table_data.append(row)
    # 创建DataFrame并保存Excel
    df = pd.DataFrame(table_data)
    df = df[['key'] + lang_codes]  # 固定第一列为key
    df.to_excel(output_file, index=False, engine='openpyxl')
    print(f"成功生成Excel文件: {output_file}")

if __name__ == "__main__":
    import sys
    if len(sys.argv) < 2:
        print("使用方法：python jsons_to_excel.py [JSON文件匹配模式]")
        sys.exit(1)
    
    input_json_files = sys.argv[1:]
    jsons_to_excel(input_json_files)