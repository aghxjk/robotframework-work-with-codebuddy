*** Settings ***
Documentation     公共资源文件 - 登录关键字、Cookie复用、浏览器初始化、公共变量
Library           SeleniumLibrary
Library           ${CURDIR}${/}..${/}..${/}..${/}src${/}libraries${/}cookie_helper.py

*** Variables ***
${BASE_URL}       https://test.banxueya.com/admin
${LOGIN_URL}      ${BASE_URL}/#/login
${USERNAME}       549396579
${PASSWORD}       dw2025

*** Keywords ***
初始化浏览器
    ${chrome_options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys, selenium.webdriver
    Call Method    ${chrome_options}    add_argument    --no-sandbox
    Call Method    ${chrome_options}    add_argument    --disable-dev-shm-usage
    Call Method    ${chrome_options}    add_argument    --disable-gpu
    Create Webdriver    Chrome    options=${chrome_options}
    Maximize Browser Window
    Set Selenium Speed    0.5s
    Set Selenium Timeout    30s

表单登录
    [Documentation]    通过登录表单完成登录，并将Cookie保存供后续套件复用
    Go To    ${LOGIN_URL}
    Wait Until Page Contains Element    xpath=//input[@type='text' or @type='tel' or contains(@placeholder,'账号') or contains(@placeholder,'用户名')]    timeout=15s
    ${username_input}=    Get WebElement    xpath=//input[@type='text' or @type='tel' or contains(@placeholder,'账号') or contains(@placeholder,'用户名')]
    Input Text    ${username_input}    ${USERNAME}
    Input Text    xpath=//input[@type='password']    ${PASSWORD}
    Click Element    xpath=//button[@type='submit' or contains(text(),'登录') or contains(.,'登录')]
    Wait Until Location Does Not Contain    /login    timeout=15s
    Log    表单登录成功，保存Cookie中...
    ${cookies}=    Get Cookies    as_dict=False
    ${cookie_list}=    Evaluate    [{'name': c.name, 'value': c.value, 'domain': c.domain, 'path': c.path} for c in $cookies]
    Save Cookies    ${cookie_list}
    Log    Cookie已保存，有效期1小时

Cookie登录
    [Documentation]    直接注入已保存的Cookie恢复登录态，跳过登录表单
    Go To    ${BASE_URL}
    ${cookies}=    Load Cookies
    FOR    ${cookie}    IN    @{cookies}
        Add Cookie    ${cookie}[name]    ${cookie}[value]    domain=${cookie}[domain]    path=${cookie}[path]
    END
    Reload Page
    Wait Until Location Does Not Contain    /login    timeout=15s
    Log    Cookie登录成功，已恢复登录态

打开浏览器并登录
    [Documentation]    Suite Setup专用：优先复用Cookie，Cookie失效时自动降级为表单登录
    初始化浏览器
    ${has_cookies}=    Cookies Exist
    IF    ${has_cookies}
        Log    检测到有效Cookie，跳过登录表单
        Cookie登录
    ELSE
        Log    无有效Cookie，执行表单登录
        表单登录
    END
