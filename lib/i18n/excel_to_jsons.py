import pandas as pd
import json

def nested_set(dic, keys, value):
    """递归创建嵌套字典结构"""
    for key in keys[:-1]:
        dic = dic.setdefault(key, {})
    dic[keys[-1]] = value

def excel_to_jsons(excel_file, key_separator='.'):
    """
    将Excel文件转换为多个JSON文件
    :param excel_file: 输入的Excel文件路径
    """
    # 读取Excel文件，假设第一行为表头
    df = pd.read_excel(excel_file, header=0, keep_default_na=False)
    
    # 获取所有语言列（排除第一列key列）
    languages = df.columns[1:].tolist()
    
    # 初始化翻译字典 {语言: 嵌套字典结构}
    translations = {lang: {} for lang in languages}
    
    # 遍历每一行数据
    for _, row in df.iterrows():
        key = row.iloc[0]
        if pd.isna(key):
            continue
        
        # 拆分key为嵌套结构
        key_parts = key.split(key_separator)

        # 为每种语言创建对应的嵌套结构
        for idx, lang in enumerate(languages, start=1):
            value = row.iloc[idx]
            if not pd.isna(value):
                nested_set(translations[lang], key_parts, str(value).strip())
    
    # 将字典写入JSON文件
    for lang in languages:
        output_file = f"{lang}.i18n.json"
        with open(output_file, 'w', encoding='utf-8') as f:
            json.dump(translations[lang], f, ensure_ascii=False, indent=2)
        print(f"已生成文件：{output_file}")

if __name__ == "__main__":
    import sys
    if len(sys.argv) < 2:
        print("使用方法：python excel_to_jsons.py <excel文件路径>")
        sys.exit(1)
    
    input_excel_file = sys.argv[1]
    excel_to_jsons(input_excel_file)