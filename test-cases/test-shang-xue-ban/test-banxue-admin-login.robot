*** Settings ***
Documentation     伴学鸭管理后台登录测试
Resource          resources/common.resource
Suite Setup       打开浏览器并登录
Suite Teardown    Close All Browsers

*** Test Cases ***
管理后台登录成功测试
    [Documentation]    验证登录后能成功进入后台（支持表单登录与Cookie登录两种路径）
    [Tags]    banxue    login    smoke
    ${current_url}=    Get Location
    Should Not Contain    ${current_url}    /login    msg=页面仍在登录页，登录失败
    Log    登录成功，当前页面: ${current_url}
