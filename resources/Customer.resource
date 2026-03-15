*** Settings ***
Library    SeleniumLibrary
Variables    ../variables/customers.py
Resource    App.resource

*** Keywords ***
Click Customer If Data Is Loaded In Table
    [Arguments]    ${customer_row}
    Navigate    Customers
    Wait Until Element Is Visible    ((//tbody//tr)[${customer_row}]//td)[2]
    Click Element    ((//tbody//tr)[${customer_row}]//td)[2]

Fill Customer Data Form
    [Arguments]    ${customer}
    Wait Until Element Is Visible    ${customers_txt_first_name}

    Clear Then Input Text    ${customers_txt_first_name}    ${customer['first_name']}
    Clear Then Input Text    ${customers_txt_last_name}    ${customer['last_name']}
    Clear Then Input Text    ${customers_txt_email}    ${customer['email']}
    Input Text    ${customers_txt_birthday}    ${customer['birthday']}
    Clear Then Input Text    ${customers_txt_address}    ${customer["address"]}
    Clear Then Input Text    ${customers_txt_city}    ${customer["city"]}
    Clear Then Input Text    ${customers_txt_stateAbbr}    ${customer['state']}
    Clear Then Input Text    ${customers_txt_zipcode}    ${customer['zipcode']}
    Clear Then Input Text    ${customers_txt_password}    ${customer['password']}
    Clear Then Input Text    ${customers_txt_confirm_password}    ${customer['password']}
    Click Button    ${customers_btn_save}

Update Customer Data
    [Arguments]    ${customer_row}    ${new_customer_details}
    Click Customer If Data Is Loaded In Table    ${customer_row}
    Fill Customer Data Form    ${new_customer_details}
    Wait Until Element Is Visible    //div[text()="Customer updated"]
    Sleep    1s

Add New Customer
    [Arguments]    ${customer}
    Navigate    Customers
    Open Create Modal
    Fill Customer Data Form    ${customer}
    Wait Until Element Is Visible    //div[text()="Customer created"]
    Sleep    1s

Verify Customer Identity Details
    [Arguments]    ${customer}
    ${customer_row}    Get Customer Row    ${customer}
    Click Customer If Data Is Loaded In Table    ${customer_row}
    Wait Until Element Is Visible    ${customers_txt_first_name}

    ${locators}    Create List    ${customers_txt_first_name}    ${customers_txt_last_name}    ${customers_txt_email}    
    ...    ${customers_txt_birthday}    ${customers_txt_address}    ${customers_txt_city}    ${customers_txt_stateAbbr}    
    ...    ${customers_txt_zipcode}    ${customers_txt_password}    ${customers_txt_confirm_password}
    ${expected_values}    Create List    ${customer['first_name']}    ${customer['last_name']}    ${customer['email']}    
    ...    ${customer['birthday']}    ${customer["address"]}    ${customer["city"]}    ${customer['state']}    ${customer['zipcode']}    
    ...    ${customer['password']}    ${customer['password']}

    FOR    ${i}    ${locator}    IN ENUMERATE    @{locators}
        Mouse Over    ${locator}
        ${value_text}    Get Value    ${locator}
        IF    '${locator}'=='${customers_txt_birthday}'
            ${value_text}    Format Birthday    ${value_text}
        END
        Should Be Equal As Strings    ${expected_values[${i}]}    ${value_text}
    END
    
Verify Customer Is In The Table
    [Arguments]    ${customer}
    ${customer_row}    Get Customer Row    ${customer}
    Wait Until Element Is Visible    ((//tbody//tr)[${customer_row}]//td)[2]

    ${name_in_table}    Get Text    ((//tbody//tr)[${customer_row}]//td)[2]
    ${name_in_table}    Clean Text    ${name_in_table}

    ${expected_name}    Set Variable    ${customer['first_name']} ${customer['last_name']}
    Should Be Equal As Strings    ${expected_name}    ${name_in_table}

Get Customer Row
    [Arguments]    ${customer}
    Navigate    Customers
    ${web_elements}    Get WebElements    //tbody//tr
    
    FOR    ${i}    ${element}    IN ENUMERATE    @{web_elements}
        ${row_index}    Set Variable    ${i+1}
        ${name}    Get Text    ((//tbody//tr)[${row_index}]//td)[2]
        ${name}    Clean Text    ${name}
        Return From Keyword If    "${name}"=="${customer['first_name']} ${customer['last_name']}"    ${i+1}
    END

Get Customer Information
    [Arguments]    ${customer_row}
    Wait Until Element Is Visible    ((//tbody//tr)[${customer_row}]//td)[2]

    ${name}            Get Text    ((//tbody//tr)[${customer_row}]//td)[2]
    ${last_seen}       Get Text    ((//tbody//tr)[${customer_row}]//td)[3]
    ${orders}          Get Text    ((//tbody//tr)[${customer_row}]//td)[4]
    ${total_spent}     Get Text    ((//tbody//tr)[${customer_row}]//td)[5]
    ${latest_purchase}    Get Text    ((//tbody//tr)[${customer_row}]//td)[6]
    ${news}            Get Element Attribute    (((//tbody//tr)[${customer_row}])//td)[7]//*[name()="svg"]    aria-label
    ${segment_elements}    Get WebElements    ((//tbody//tr)[${customer_row}]//td)[8]//div//div

    ${segments}    Set Variable    ${EMPTY}
    FOR    ${index}    ${segment}    IN ENUMERATE    @{segment_elements}
        ${segment_name}    Get Text    ((//tbody//tr)[${customer_row}]//td)[8]//div//div[${index+1}]//span
        Run Keyword If    '${segments}' == ''    Set Suite Variable    ${segments}    ${segment_name}    ELSE    Set Suite Variable    ${segments}    ${segments}, ${segment_name}
    END

    ${info}    Create Dictionary
    ...    name=${name}
    ...    last_seen=${last_seen}
    ...    orders=${orders}
    ...    total_spent=${total_spent}
    ...    latest_purchase=${latest_purchase}
    ...    news=${news}
    ...    segments=${segments}

    RETURN    ${info}

Log Customer Information
    [Arguments]    ${customer_number}    ${info}
    Log To Console    ===== User ${customer_number} =====
    Log To Console    Name: ${info}[name]
    Log To Console    Last seen: ${info}[last_seen]
    Log To Console    Orders: ${info}[orders]
    Log To Console    Total spent: ${info}[total_spent]
    Run Keyword If    '${info}[latest_purchase]' != ''    Log To Console    Latest purchase: ${info}[latest_purchase]
    Log To Console    News: ${info}[news]
    Run Keyword If    '${info}[segments]' != ''    Log To Console    Segments: ${info}[segments]
    Log To Console    message=

Log Customer Spending
    [Arguments]    ${display_index}    ${customer_info}
    Log To Console    ${display_index}. ${customer_info}[name]: $${customer_info}[total_spent]

Format Birthday
    [Arguments]    ${date}
    ${formatted}    Evaluate    "/".join("${date}".split("-")[:0:-1]+["${date}".split("-")[0]])
    RETURN    ${formatted}

Open Create Modal
    Click Element    //a[text()="Create"]
    Wait Until Element Is Visible    //h6[descendant::span[text()="Create Customer"]]