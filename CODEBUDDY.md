# CODEBUDDY.md This file provides guidance to CodeBuddy when working with code in this repository.

## 项目概述

Robot Framework是一个通用的开源自动化框架，用于验收测试、验收测试驱动开发(ATDD)和机器人流程自动化(RPA)。它使用简单的纯文本语法，并且可以通过通用和自定义库轻松扩展。

## 常用开发命令

### 安装开发依赖
```bash
pip install -r requirements-dev.txt          # 安装所有开发依赖
pip install -r utest/requirements.txt       # 仅安装单元测试依赖
pip install -r atest/requirements.txt        # 仅安装验收测试依赖
```

### 代码格式化
```bash
invoke format                    # 格式化 src/atest/utest 目录的代码（lint -> black -> isort）
invoke format -t src            # 仅格式化 src 目录
```

### 运行测试
```bash
atest/run.py                                    # 运行所有验收测试
atest/run.py atest/robot/path/to/test.robot     # 运行单个验收测试
atest/run.py --exclude require-lxml             # 排除lxml相关测试
utest/run.py                                    # 运行所有单元测试
python -m robot tests.robot                     # 运行Robot测试文件
python -m robot.run tests.robot                 # 同上
```

### 其他工具
```bash
invoke --list                    # 列出所有可用任务
invoke --help format             # 查看格式化任务详情
invoke library-docs BuiltIn      # 生成标准库文档
invoke build-libdoc              # 更新Libdoc HTML模板
invoke set-version 7.5.0         # 设置版本号
python -m robot.libdoc LibraryName doc.html    # 生成库文档
python -m robot.rebot output.xml                # 后处理输出
```

## 架构概述

### 核心模块结构 (src/robot/)

```
robot/
├── api/          # 公共API接口（deco.py装饰器、interfaces.py核心接口、logger.py日志）
├── conf/         # 配置模块（settings.py命令行配置、languages.py语言支持）
├── htmldata/     # HTML模板和样式
├── libdocpkg/    # 库文档生成工具
├── libraries/    # 标准库（BuiltIn、Collections、String、XML等12个标准库）
├── model/        # 数据模型（TestSuite、TestCase、Keyword等核心对象）
├── output/       # 输出处理（logger.py日志系统、listeners.py监听器）
├── parsing/      # 测试数据解析器
├── reporting/    # 报告生成
├── result/       # 结果处理和模型
├── running/      # 测试执行引擎（bodyrunner.py、suiterunner.py等）
├── utils/        # 工具函数
└── variables/    # 变量处理
```

### 执行流程

1. **解析阶段** (parsing/): 读取.robot文件，解析成模型对象
2. **构建阶段** (running/builder/): 加载测试库和资源文件，构建可执行测试套件
3. **执行阶段** (running/): 按顺序执行测试用例，处理关键字、变量、控制流
4. **结果阶段** (result/): 收集执行结果，生成XML输出
5. **报告阶段** (output/): 生成HTML报告、日志、输出文件

### 关键设计模式

- **Visitor模式**: model/visitor.py定义访问者接口，遍历AST处理不同节点类型
- **Builder模式**: running/builder/中的各种Builder类构建复杂对象
- **工厂模式**: libraries/中通过动态方法发现机制加载库关键字
- **Importer模式**: running/importer.py统一管理库和资源的导入

### 标准库位置

内置标准库位于 `libraries/` 目录：
- BuiltIn.py (最大，196KB) - 核心关键字
- Collections.py - 列表/字典操作
- String.py - 字符串处理
- XML.py - XML操作
- OperatingSystem.py - OS操作
- DateTime.py - 日期时间处理
- Process.py - 进程管理
- Telnet.py - Telnet连接
- Dialogs.py - GUI对话框
- Screenshot.py - 截图

### 测试结构

- **atest/** - 验收测试（用Robot Framework编写）
  - robot/ - 测试执行器
  - testdata/ - 测试数据文件
  - run.py - 执行脚本
  
- **utest/** - 单元测试（用Python unittest编写）
  - 按模块组织测试文件，命名需以test_开头

### CLI入口点

- `robot` → robot.run.run_cli
- `rebot` → robot.rebot.rebot_cli
- `libdoc` → robot.libdoc.libdoc_cli

## 代码规范

- 使用ruff + black + isort进行代码格式化
- 所有公共API必须有类型注解
- 类型注解使用字符串形式兼容Python 3.8+
- 遵循PEP-8和PEP-257文档规范
- 使用`# fmt: skip`禁用特定行的自动格式化
