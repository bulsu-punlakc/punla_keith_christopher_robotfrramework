*** Settings ***
Library    ../libraries/Customers.py
Resource    ../resources/App.resource
Resource    ../resources/Customer.resource
Resource    ../resources/Task.resource

Suite Setup    Suite Init

*** Test Cases ***
TEST-00001
    [Documentation]    Add 5 Customers From API And Verify If Customer Data Is Added
    Create Customers And Verify Added Data    customers=${USERS[:5]}

TEST-0002
    [Documentation]    Update Customers 6-10 And Verify If Customer Data Is Updated
    Update Customers And Verify Data Is Updated    customers=${USERS[5:]}

TEST-0003
    [Documentation]    Log Customer's Data
    Log Customer Table Data

TEST-0004
    [Documentation]    Log Customer's With Spending And Calculate If Total Spending Of All Customers Meets The Minimum Threshold
    Analyze User Spendings And Calculate If Total Meets Min Threshold

*** Keywords ***
Suite Init
    Launch Browser And Open Website
    Login
    ${users}    Get All Customers
    Set Suite Variable    ${USERS}    ${users}
