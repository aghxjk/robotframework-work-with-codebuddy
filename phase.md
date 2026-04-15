# Robot Framework 功能总结

## 项目概述

Robot Framework 是一个通用的开源自动化框架，主要用于：
- **验收测试 (Acceptance Testing)**
- **验收测试驱动开发 (ATDD)**
- **机器人流程自动化 (RPA)**

### 核心特性

- 使用**简单的纯文本语法**，易于阅读和编写
- 基于 **Python** 实现，可轻松扩展
- **跨平台**：支持 Windows、Linux、macOS
- 拥有丰富的**标准库**和**生态系统**

## 标准库 (12个)

| 库名 | 功能 |
|------|------|
| BuiltIn | 核心关键字（最常用，196KB） |
| Collections | 列表、字典等集合操作 |
| String | 字符串处理 |
| XML | XML 操作 |
| OperatingSystem | 操作系统操作 |
| DateTime | 日期时间处理 |
| Process | 进程管理 |
| Telnet | Telnet 连接 |
| Dialogs | GUI 对话框 |
| Screenshot | 截图功能 |
| Remote | 远程库接口 |
| Easter | 复活节日期计算 |

## 快速使用

### 基本测试用例示例

```robotframework
*** Settings ***
Documentation     示例测试套件
Library           OperatingSystem

*** Test Cases ***
文件操作测试
    Create File    ${CURDIR}/example.txt    Hello Robot Framework
    File Should Exist    ${CURDIR}/example.txt
    ${content}=    Get File    ${CURDIR}/example.txt
    Should Contain    ${content}    Robot Framework
```

### 常用命令

```bash
# 运行测试
robot tests.robot                          # 运行单个测试文件
robot tests/                               # 运行目录下所有测试
robot --variable BROWSER:Firefox tests/    # 设置变量运行
robot --dryrun tests.robot                 # 试运行（不执行关键字）

# 工具命令
rebot output.xml                           # 后处理输出文件
libdoc LibraryName doc.html                # 生成库文档
testdoc tests.robot doc.html               # 生成测试文档

# Python模块方式
python -m robot tests.robot
python -m robot.rebot output.xml
```

## 核心模块架构

```
src/robot/
├── api/           # 公共API（装饰器、接口定义）
├── conf/          # 配置（设置、语言）
├── libraries/     # 标准库实现
├── model/         # 数据模型（Suite、Case、Keyword）
├── parsing/       # 测试数据解析器
├── running/       # 测试执行引擎
├── result/        # 结果处理
├── output/        # 输出（报告、日志）
└── utils/         # 工具函数
```

## 变量使用

```robotframework
*** Variables ***
${STRING_VAR}      Hello World
@{LIST_VAR}        item1    item2    item3
&{DICT_VAR}         key1=value1    key2=value2

*** Test Cases ***
变量示例
    Log    ${STRING_VAR}
    Log Many    @{LIST_VAR}
    Log Dictionary    &{DICT_VAR}
```

## 关键字定义

### Python 关键字

```python
from robot.api.deco import keyword

class MyLibrary:
    @keyword(name='自定义关键字')
    def my_keyword(self, arg1, arg2):
        """这是关键字文档"""
        return arg1 + arg2
```

### Robot 关键字

```robotframework
*** Keywords ***
我的关键字
    [Arguments]    ${arg1}    ${arg2}
    Log    参数1: ${arg1}
    Log    参数2: ${arg2}
    RETURN    ${arg1}${arg2}
```

## 测试标签和条件执行

```robotframework
*** Test Cases ***
持续集成测试
    [Tags]    ci    smoke
    Log    这是一个冒烟测试

跳过测试
    [Tags]    skip
    Log    这个测试会被跳过

条件测试
    IF    '${ENV}' == 'PROD'
        Log    生产环境
    ELSE
        Log    测试环境
    END
```

## 执行流程

1. **解析** → 读取 .robot 文件，解析语法
2. **构建** → 加载库、资源文件，构建测试套件
3. **执行** → 按顺序执行测试用例和关键字
4. **记录** → 收集结果生成 XML 输出
5. **报告** → 生成 HTML 报告和日志

## Web UI 自动化测试 (SeleniumLibrary)

### 安装Selenium相关库

```bash
pip install robotframework-seleniumlibrary selenium webdriver-manager
```

### 微博页面测试示例

**测试用例文件**: `test-cases/weibo_test.robot`

```robotframework
*** Settings ***
Documentation     微博网页功能测试 - 测试同城、实时、榜单标签点击
Library           SeleniumLibrary
Suite Setup       Open Browser And Setup
Suite Teardown    Close All Browsers

*** Variables ***
${WEIBO_URL}      https://weibo.com/
${TAB_TONGCHENG}  同城
${TAB_SHISHI}     实时
${TAB_BANGDAN}    榜单

*** Test Cases ***
验证微博页面标签点击功能
    [Documentation]    打开微博页面，依次点击同城、实时、榜单标签
    [Tags]    weibo    smoke
    打开微博页面
    点击同城标签
    点击实时标签
    点击榜单标签

*** Keywords ***
打开微博页面
    Go To    ${WEIBO_URL}
    Wait Until Page Contains    微博    timeout=30s

点击同城标签
    Click Element    xpath=//*[contains(text(),'同城')]

点击实时标签
    Click Element    xpath=//*[contains(text(),'实时')]

点击榜单标签
    Click Element    xpath=//*[contains(text(),'榜单')]

Open Browser And Setup
    ${chrome_options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys, selenium.webdriver
    Call Method    ${chrome_options}    add_argument    --no-sandbox
    Call Method    ${chrome_options}    add_argument    --disable-dev-shm-usage
    Create Webdriver    Chrome    options=${chrome_options}
    Set Selenium Speed    0.5s
```

### 执行测试命令

```bash
# 基本运行
cd test-cases && python3 -m robot weibo_test.robot

# 指定输出目录和日志级别
cd test-cases && python3 -m robot --outputdir results --loglevel DEBUG weibo_test.robot

cd test-cases && python3 -m robot --outputdir results $(find . -name "*.robot") 2>&1
```

### 查看测试报告

```bash
open test-cases/results/report.html   # 打开HTML测试报告 (macOS)
open test-cases/results/log.html       # 打开详细执行日志 (macOS)
```

### 测试结果文件

| 文件 | 说明 |
|------|------|
| `results/output.xml` | XML格式的测试输出 |
| `results/log.html` | 详细的执行日志（包含每步操作） |
| `results/report.html` | HTML测试报告（摘要和统计） |

---

## 开发相关

### 安装开发依赖

```bash
pip install -r requirements-dev.txt
pip install -r utest/requirements.txt
pip install -r atest/requirements.txt
```

### 代码格式化

```bash
invoke format                    # 格式化所有代码
invoke format -t src            # 仅格式化 src 目录
```

### 运行测试

```bash
atest/run.py                    # 验收测试
utest/run.py                    # 单元测试
```

### 版本信息

- **最低 Python 版本**: 3.8
- **当前版本**: 7.5.dev1 (开发中)
