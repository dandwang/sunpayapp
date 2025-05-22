import json
import sys

def merge_dicts(b_dict, a_dict):
    for key in b_dict:
        if key in a_dict:
            if isinstance(b_dict[key], dict) and isinstance(a_dict[key], dict):
                merge_dicts(b_dict[key], a_dict[key])
            else:
                b_dict[key] = a_dict[key]

def main():
    if len(sys.argv) < 3:
        print("使用方法: python update_json.py A.json B.json")
        sys.exit(1)
    
    file_a = sys.argv[1]
    file_b = sys.argv[2]

    # 读取JSON文件
    try:
        with open(file_a, 'r', encoding='utf-8') as f:
            a_data = json.load(f)
        with open(file_b, 'r', encoding='utf-8') as f:
            b_data = json.load(f)
    except FileNotFoundError as e:
        print(f"错误: 文件未找到 - {e}")
        sys.exit(1)
    except json.JSONDecodeError as e:
        print(f"错误: JSON解析失败 - {e}")
        sys.exit(1)

    # 合并数据
    merge_dicts(b_data, a_data)

    # 写回文件B
    try:
        with open(file_b, 'w', encoding='utf-8') as f:
            json.dump(b_data, f, ensure_ascii=False, indent=2)
        print(f"成功更新 {file_b}")
    except IOError as e:
        print(f"错误: 写入文件失败 - {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()