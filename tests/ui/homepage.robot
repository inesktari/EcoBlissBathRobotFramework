*** Settings ***
Documentation       Tests for EcoBlissBath homepage

Resource            ../../resources/keywords.resource

Test Teardown     Close Browser Session

*** Test Cases ***
Test Logo Presence
    [Documentation]    Verify logo EcoBlissBath visibility
    [Tags]    smoke
    Open EcoBlissBath Website
    Verify Home Page Logo Is Visible

Homepage Displays Essential Elements
    [Documentation]    Verify that essential homepage elements are visible.
    Open EcoBlissBath Website
    Element Should Be Visible    ${HOME_LOGO}
    Element Should Be Visible    ${NAV_PRODUCTS_LINK}
    Element Should Be Visible    ${NAV_REVIEWS_LINK}
    Element Should Be Visible    ${HOME_HEADING}
    Element Should Be Visible    ${HOME_BROWSE_PRODUCTS_BUTTON}
    Wait Until Element Is Visible    ${PRODUCT_CARD}    ${TIMEOUT}
    Element Should Be Visible    ${PRODUCT_HOME_NAME}
    Element Should Be Visible    ${PRODUCT_HOME_PRICE}
    Element Should Be Visible    ${PRODUCT_DETAILS_LINK}
    Element Should Be Visible    ${FOOTER}
    Element Should Not Be Visible    ${CART_ICON}
    Element Should Not Be Visible    ${LOGOUT_LINK}

Homepage Browse Products Opens Catalog
    [Documentation]    Verify that the homepage button opens the product catalog.
    Open EcoBlissBath Website
    Open Product Catalog From Homepage
    Verify Product Catalog Is Displayed