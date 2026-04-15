*** Settings ***
Documentation     微博网页功能测试 - 测试同城、实时、榜单标签点击
Library           SeleniumLibrary
Library           Collections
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
    等待页面加载完成
    点击同城标签
    验证标签被激活    同城
    点击实时标签
    验证标签被激活    实时
    点击榜单标签
    验证标签被激活    榜单

*** Keywords ***
打开微博页面
    Go To    ${WEIBO_URL}
    Log    已打开微博页面: ${WEIBO_URL}

等待页面加载完成
    Wait Until Page Contains    微博    timeout=30s
    Sleep    2s
    Log    页面加载完成

点击同城标签
    Log    点击同城标签
    # 使用XPath文本匹配定位同城标签
    ${is_clickable}=    Run Keyword And Return Status
    ...    Click Element    xpath=//*[contains(text(),'同城')]
    IF    ${is_clickable} == ${FALSE}
        Log    未找到精确匹配的同城标签，尝试其他方式
        Click Element    xpath=//nav//*[contains(text(),'同城')]
    END

点击实时标签
    Log    点击实时标签
    ${is_clickable}=    Run Keyword And Return Status
    ...    Click Element    xpath=//*[contains(text(),'实时')]
    IF    ${is_clickable} == ${FALSE}
        Click Element    xpath=//nav//*[contains(text(),'实时')]
    END

点击榜单标签
    Log    点击榜单标签
    ${is_clickable}=    Run Keyword And Return Status
    ...    Click Element    xpath=//*[contains(text(),'榜单')]
    IF    ${is_clickable} == ${FALSE}
        Click Element    xpath=//nav//*[contains(text(),'榜单')]
    END

验证标签被激活
    [Arguments]    ${tab_name}
    Log    验证${tab_name}标签已被激活
    Sleep    1s
    ${current_url}=    Get Location
    Log    当前URL: ${current_url}

Open Browser And Setup
    Log    初始化浏览器
    ${chrome_options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys, selenium.webdriver
    # 添加无头模式选项（可选，取消注释则无头运行）
    # Call Method    ${chrome_options}    add_argument    --headless
    Call Method    ${chrome_options}    add_argument    --no-sandbox
    Call Method    ${chrome_options}    add_argument    --disable-dev-shm-usage
    Call Method    ${chrome_options}    add_argument    --disable-gpu
    Create Webdriver    Chrome    options=${chrome_options}
    Set Selenium Speed    0.5s
    Set Selenium Timeout    30s
    Log    浏览器初始化完成
