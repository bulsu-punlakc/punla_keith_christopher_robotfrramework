*** Settings ***
Library    SeleniumLibrary


*** Variables ***
${BROWSER}    chrome
${PLACEHOLDER_WEBSITE_URL}    https://marmelab.com/react-admin-demo
${USERNAME}    demo
${PASSWORD}    DemoPass123@#
@{sales_submenu}    Orders    Invoices
@{catalog_submenu}    Posters    Categories
@{customers_submenu}    Customers    Segments
&{MENU}    Sales=${sales_submenu}    Catalog=${catalog_submenu}    Customers=${customers_submenu}
@{USERS}


*** Keywords ***
Launch Browser And Open Website
    [Arguments]    ${website_link}=${PLACEHOLDER_WEBSITE_URL}
    Open Browser    ${website_link}    ${BROWSER}    options=add_argument("--start-maximized")
    Wait Until Element Is Visible    //input[@name="username"]

Login
    [Arguments]    ${username}=${USERNAME}    ${password}=${PASSWORD}
    Input Text    //input[@name="username"]    ${username}
    Input Text    //input[@name="password"]    ${password}
    Click Button    //button[@type="submit"]

Get Parent Menu
    [Arguments]    ${sub_menu}
    FOR    ${key}    IN    @{MENU.keys()}
        Return From Keyword If    "${sub_menu}" in ${MENU['${key}']}    //li[descendant::p[text()="${key}"]]
    END
    RETURN    ${None}
    
Navigate
    [Arguments]    ${sub_menu_option}=Dashboard
    ${sub_menu_locator}    Set Variable    //a[descendant::p[text()="${sub_menu_option}"]]
    ${status}    Run Keyword And Return Status    Element Should Be Visible    ${sub_menu_locator}
    IF    not ${status}
        ${parent_menu}    Get Parent Menu    ${sub_menu_option}
        Click Element    ${parent_menu}
        Wait Until Element Is Visible    ${sub_menu_locator}
    END
    Click Element    ${sub_menu_locator}
    Wait Until Element Is Visible    //h6[//span[text()="${sub_menu_option}"]]
    Run Keyword If    "${sub_menu_option}"=="Customers"    Sleep    1s

Clean Text
    [Arguments]    ${text}
    IF    "\\n" in """${text}"""
        ${text}    Evaluate    """${text}""".replace("\\n","")[1:]
    END
    Return From Keyword    ${text}

Clear Then Input Text
    [Arguments]    ${locator}    ${text}
    Press Keys    ${locator}    CTRL+a    BACKSPACE
    Input Text    ${locator}    ${text}