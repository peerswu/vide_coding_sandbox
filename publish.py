#!/usr/bin/env python3
import os
import sys
import shutil
import re
import argparse

def validate_project_name(project_name):
    """验证项目名是否只包含英文字符和下划线"""
    pattern = re.compile(r'^[a-zA-Z_]+$')
    return bool(pattern.match(project_name))

def main():
    # 解析命令行参数
    parser = argparse.ArgumentParser(description='发布项目配置')
    parser.add_argument('project_name', help='项目名称（只能包含英文字符和下划线）')
    parser.add_argument('--provider', 
                       choices=['claude', 'codex'],
                       default='claude',
                       help='provider类型，可选值：claude、codex（默认：claude）')
    
    args = parser.parse_args()
    project_name = args.project_name
    provider = args.provider
    
    # 验证项目名
    if not validate_project_name(project_name):
        print("错误: 项目名只能包含英文字符和下划线")
        sys.exit(1)
    
    # 检查resource目录是否存在
    resource_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), provider))
    if not os.path.exists(resource_dir):
        print(f"错误: 资源目录 {resource_dir} 不存在")
        sys.exit(1)
    
    # 创建target目录
    target_dir = "target"
    if not os.path.exists(target_dir):
        os.makedirs(target_dir)
    
    # 创建项目目录
    project_dir = os.path.join(os.path.abspath(target_dir), project_name)
    if os.path.exists(project_dir):
        print(f"错误: 项目目录 {project_dir} 已存在")
        sys.exit(1)
    
    # 复制资源文件
    try:
        shutil.copytree(resource_dir, project_dir)
        print(f"成功复制资源文件到 {project_dir}")
    except Exception as e:
        print(f"错误: 复制文件时出错 - {e}")
        sys.exit(1)
    
    # 替换文件中的project_name_placeholder占位符
    for root, dirs, files in os.walk(project_dir):
        for file in files:
            file_path = os.path.join(root, file)
            
            # 读取文件内容
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # 替换project_name_placeholder占位符
            new_content = content.replace('project_name_placeholder', project_name)
            
            # 写回文件
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(new_content)
    
    print(f"成功发布项目配置到 {project_dir}")

if __name__ == "__main__":
    main()