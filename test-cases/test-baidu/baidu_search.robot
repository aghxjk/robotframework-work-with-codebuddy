*** Settings ***
Documentation     百度搜索测试 - 验证vibe coding搜索功能
Library           SeleniumLibrary
Library           Collections
Library           String
Suite Setup       Open Browser And Setup
Suite Teardown    Close All Browsers

*** Variables ***
${BAIDU_URL}      https://www.baidu.com/
${BAIDU_SEARCH_URL}    https://www.baidu.com/s?wd=
${SEARCH_KEYWORD}    vibe coding 学习资源

*** Test Cases ***
百度搜索vibe_coding测试
    [Documentation]    打开百度首页，搜索"vibe coding 学习资源"，验证结果包含vibe coding
    [Tags]    baidu    search    smoke
    打开百度搜索页面
    验证搜索结果包含关键词

*** Keywords ***
打开百度搜索页面
    Log    打开百度搜索页面
    # 使用URL直接进行搜索，避免首页弹窗问题
    ${encoded_keyword}=    Evaluate    urllib.parse.quote("vibe coding 学习资源")    urllib
    ${search_url}=    Set Variable    https://www.baidu.com/s?wd=${encoded_keyword}
    Log    搜索URL: ${search_url}
    Go To    ${search_url}
    # 等待页面加载完成
    Sleep    5s
    ${current_url}=    Get Location
    Log    当前URL: ${current_url}
    Log    搜索结果页面加载完成

验证搜索结果包含关键词
    Log    验证搜索结果包含: ${SEARCH_KEYWORD}
    # 验证页面标题包含关键词（转小写后比较）
    ${title}=    Get Title
    Log    页面标题: ${title}
    ${title_lower}=    Convert To Lowercase    ${title}
    Should Contain    ${title_lower}    vibe coding    msg=页面标题不包含vibe coding

    # 验证搜索结果内容包含关键词（转小写后比较）
    ${page_source}=    Get Source
    ${content_lower}=    Convert To Lowercase    ${page_source}
    Should Contain    ${content_lower}    vibe coding    msg=搜索结果页面不包含vibe coding

    # 获取搜索结果数量
    ${results_count}=    Get Element Count    xpath=//h3[contains(@class,'t')]
    Log    找到 ${results_count} 个搜索结果
    Should Be True    ${results_count} > 0    msg=未找到任何搜索结果

    Log    验证通过！搜索结果包含vibe coding

Open Browser And Setup
    Log    初始化浏览器
    ${chrome_options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys, selenium.webdriver
    Call Method    ${chrome_options}    add_argument    --no-sandbox
    Call Method    ${chrome_options}    add_argument    --disable-dev-shm-usage
    Call Method    ${chrome_options}    add_argument    --disable-gpu
    Create Webdriver    Chrome    options=${chrome_options}
    Set Selenium Speed    0.3s
    Set Selenium Timeout    30s
    Log    浏览器初始化完成
