*** Settings ***
Library    SeleniumLibrary
Resource    ../resources/Customer.resource

*** Variables ***
${MIN_THRESHOLD}    3500

*** Keywords ***
Create Customers And Verify Added Data
    [Arguments]    ${customers}
    FOR    ${customer}    IN    @{customers}
        Add New Customer    ${customer}
        Verify Customer Identity Details    ${customer}
    END
    Verify If Customers Are In Table    ${customers}
    
Update Customers And Verify Data Is Updated
    [Arguments]    ${customers}
    FOR    ${index}    ${customer}    IN ENUMERATE   @{customers}
        Update Customer Data    ${index+6}    ${customer}
        Verify Customer Identity Details    ${customer}
    END
    Verify If Customers Are In Table    ${customers}

Verify If Customers Are In Table
    [Arguments]    ${customers}
    FOR    ${customer}    IN    @{customers}
        Verify Customer Is In The Table    ${customer}
    END

Log Customer Table Data
    Navigate    Customers
    ${table_rows}    Get WebElements    //tbody//tr
    Log To Console    message=
    FOR    ${index}    ${customer}    IN ENUMERATE    @{table_rows}
        ${row_number}    Set Variable    ${index+1}
        ${customer_info}    Get Customer Information    ${row_number}
        Log Customer Information    ${row_number}    ${customer_info}
    END
    
Analyze User Spendings And Calculate If Total Meets Min Threshold
    [Documentation]    Loop through each user row, sum their spendings, and validate total against minimum threshold.
    Navigate    Customers

    Log To Console    message=
    Log To Console    ==============================
    Log To Console    Users with spending:

    ${table_rows}    Get WebElements    //tbody//tr
    ${total_spending}    Set Variable    0
    ${display_index}    Set Variable    0

    FOR    ${index}    ${customer}    IN ENUMERATE    @{table_rows}
        ${row_number}    Set Variable    ${index+1}
        ${customer_information}    Get Customer Information    ${row_number}

        ${customer_spent_as_float}    Evaluate    float("${customer_information}[total_spent]"[1:].replace(",", ""))
        ${total_spending}    Evaluate    ${total_spending} + ${customer_spent_as_float}

        IF    ${customer_spent_as_float} > 0
            ${display_index}    Evaluate    ${display_index} + 1
            Log Customer Spending    ${display_index}    ${customer_information}
        END
    END

    ${total_spending}    Evaluate    round(${total_spending}, 2)

    Log To Console    ==============================
    Log To Console    Total Customer Spending: $${total_spending}

    Run Keyword If    ${total_spending} < ${MIN_THRESHOLD}
    ...    Fail    FAIL: Total spending ($${total_spending}) is below minimum threshold ($${MIN_THRESHOLD})
    ...    ELSE
    ...    Log To Console    PASS: Total spending ($${total_spending}) meets minimum threshold ($${MIN_THRESHOLD})
    Log To Console    ==============================