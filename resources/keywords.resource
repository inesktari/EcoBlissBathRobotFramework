*** Settings ***
Documentation       Reusable keywords for EcoBlissBath automated UI tests.

Library             SeleniumLibrary
Resource            ../resources/variables.resource
Resource            ../resources/locators.resource


*** Keywords ***
Open Test Browser
    [Documentation]    Opens the configured browser, with password manager popups disabled and a full HD window
    [Arguments]    ${url}
    ${browser}=    Evaluate    $BROWSER.lower()
    IF    $browser in ['chrome', 'headlesschrome']
        ${chrome_options}=    Set Variable    add_experimental_option("prefs", {"credentials_enable_service": False, "profile.password_manager_enabled": False, "profile.password_manager_leak_detection": False})
        Open Browser    ${url}    ${BROWSER}    options=${chrome_options}
    ELSE IF    $browser == 'firefox'
        Open Browser    ${url}    ${BROWSER}    options=set_preference("signon.rememberSignons", False)
    ELSE
        Open Browser    ${url}    ${BROWSER}
    END
    IF    $browser.startswith('headless')
        Set Window Size    1920    1080
    ELSE
        Maximize Browser Window
    END

Open EcoBlissBath Website
    [Documentation]    Opens EcoBlissBath website in the configured browser
    Open Test Browser    ${URL}

Close Browser Session
    [Documentation]    Closes the active browser session
    Close Browser

Verify Home Page Title
    [Documentation]    Verifies that the homepage title matches the expected value
    Title Should Be    ${HOME_TITLE}

Verify Home Page Logo Is Visible
    [Documentation]    Verifies that the EcoBlissBath logo is visible on the homepage
    Wait Until Element Is Visible    ${HOME_LOGO}    ${TIMEOUT}
    Element Should Be Visible    ${HOME_LOGO}

Open Product Catalog From Homepage
    [Documentation]    Opens the product catalog using the homepage button.
    Wait Until Element Is Visible    ${HOME_BROWSE_PRODUCTS_BUTTON}    ${TIMEOUT}
    Click Button    ${HOME_BROWSE_PRODUCTS_BUTTON}

Verify Product Catalog Is Displayed
    [Documentation]    Verifies that the product catalog page is displayed.
    Wait Until Location Is    ${URL}/#/products    ${TIMEOUT}
    Wait Until Element Is Visible    ${CATALOG_PRODUCT_CARD}    ${TIMEOUT}
    Page Should Contain    Nos produits

Verify Empty Cart State
    [Documentation]    Verifies that the cart displays its empty state.
    Wait Until Element Is Visible    ${EMPTY_CART_SECTION}    ${TIMEOUT}
    Element Should Contain    ${EMPTY_CART_SECTION}    Votre panier est vide.
    Page Should Not Contain Element    ${CART_LINE}
    Page Should Not Contain Element    ${CHECKOUT_BUTTON}

Verify User Is Logged In
    [Documentation]    Verifies that the user is successfully logged in
    Wait Until Element Is Visible    ${LOGOUT_LINK}    ${TIMEOUT}
    Element Should Be Visible    ${LOGOUT_LINK}

Login As Valid User
    [Documentation]    Logs in with valid user credentials
    Go To Login Page
    Input Username
    Input Password
    Submit Login
    Verify User Is Logged In

Verify Invalid Login Error Message
    [Documentation]    Verifies the error message displayed after invalid login.
    Wait Until Element Is Visible    ${LOGIN_ERROR_MESSAGE}    ${TIMEOUT}
    Element Text Should Be    ${LOGIN_ERROR_MESSAGE}    Identifiants incorrects

Verify Login Field Labels Have Error Class
    [Documentation]    Verifies that both login field labels indicate an error.
    ${email_class}=    Get Element Attribute    css=label[for="username"]    class
    ${password_class}=    Get Element Attribute    css=label[for="password"]    class
    Should Contain    ${email_class}    error
    Should Contain    ${password_class}    error

Verify User Is Not Logged In
    [Documentation]    Verifies that the user remains logged out.
    Wait Until Element Is Visible    ${LOGIN_ERROR_MESSAGE}    ${TIMEOUT}
    Page Should Not Contain Element    ${LOGOUT_LINK}

Verify Required Login Fields Error Message
    [Documentation]    Verifies the error message when login fields are empty.
    Wait Until Element Is Visible    ${LOGIN_ERROR_MESSAGE}    ${TIMEOUT}
    Element Text Should Be    ${LOGIN_ERROR_MESSAGE}    Merci de remplir correctement tous les champs

Logout User
    [Documentation]    Logs out the current user.
    Wait Until Element Is Visible    ${LOGOUT_LINK}    ${TIMEOUT}
    Click Element    ${LOGOUT_LINK}

Verify User Is Logged Out
    [Documentation]    Verifies that the navigation reflects a logged-out user.
    Wait Until Element Is Visible    ${LOGIN_LINK}    ${TIMEOUT}
    Page Should Not Contain Element    ${LOGOUT_LINK}
    Page Should Not Contain Element    ${CART_ICON}

Add First Product To Cart
    [Documentation]    Adds the first visible product on the homepage to the cart
    Wait Until Element Is Visible    ${PRODUCT_CARD}    ${TIMEOUT}
    Click Element    ${PRODUCT_DETAILS_LINK}
    Wait Until Element Is Visible    ${ADD_TO_CART_BUTTON}    ${TIMEOUT}
    Element Should Be Enabled    ${ADD_TO_CART_BUTTON}
    Click Button    ${ADD_TO_CART_BUTTON}
    Wait Until Element Is Visible    ${CART_ICON}    ${TIMEOUT}
    Element Should Be Visible    ${CART_ICON}

Open Cart
    [Documentation]    Opens the shopping cart page
    Wait Until Element Is Visible    ${CART_ICON}    ${TIMEOUT}
    Click Element    ${CART_ICON}

Open Login Page
    [Documentation]    Navigate to the login page
    Open Test Browser    ${URL}#/login

Go To Login Page
    [Documentation]    Navigates to the login page in the current browser session
    Go To    ${URL}#/login

Input Username
    [Documentation]    Input valid username into login form
    Wait Until Element Is Visible    ${LOGIN_USERNAME_INPUT}    ${TIMEOUT}
    Input Text    ${LOGIN_USERNAME_INPUT}    ${USERNAME}

Input Password
    [Documentation]    Input the given password into login form (valid password by default)
    [Arguments]    ${password}=${PASSWORD}
    Wait Until Element Is Visible    ${LOGIN_PASSWORD_INPUT}    ${TIMEOUT}
    Input Text    ${LOGIN_PASSWORD_INPUT}    ${password}

Submit Login
    [Documentation]    Click the login submit button
    Wait Until Element Is Visible    ${LOGIN_SUBMIT_BUTTON}    ${TIMEOUT}
    Click Element    ${LOGIN_SUBMIT_BUTTON}

Verify Product Is In Cart
    [Documentation]    Verifies that a product is displayed in the shopping cart
    Wait Until Element Is Visible    ${CART_PRODUCT_NAME}    ${TIMEOUT}
    Element Should Be Visible    ${CART_PRODUCT_NAME}

Verify Product Quantity In Cart
    [Documentation]    Verifies the product quantity displayed in the shopping cart
    Wait Until Element Is Visible    ${CART_PRODUCT_QUANTITY}    ${TIMEOUT}
    Textfield Value Should Be    ${CART_PRODUCT_QUANTITY}    1

Cart Should Be Loaded
    [Documentation]    Verifies that the cart has finished loading: either product lines or the empty message are displayed
    ${has_lines}=    Run Keyword And Return Status    Element Should Be Visible    ${CART_LINE}
    ${is_empty}=    Run Keyword And Return Status    Element Should Be Visible    ${EMPTY_CART_SECTION}
    Should Be True    ${has_lines} or ${is_empty}    msg=The cart is neither showing product lines nor the empty message

Clear Shopping Cart
    [Documentation]    Removes all products from the shopping cart
    Wait Until Keyword Succeeds
    ...    ${TIMEOUT}
    ...    500ms
    ...    Cart Should Be Loaded

    ${delete_count}=    Get Element Count    ${CART_DELETE_BUTTON}

    WHILE    ${delete_count} > 0
        Wait Until Element Is Visible    ${CART_DELETE_BUTTON}    ${TIMEOUT}
        Click Element    ${CART_DELETE_BUTTON}
        ${expected_count}=    Evaluate    ${delete_count} - 1

        Wait Until Keyword Succeeds
        ...    ${TIMEOUT}
        ...    200ms
        ...    Cart Delete Button Count Should Be
        ...    ${expected_count}

        ${delete_count}=    Set Variable    ${expected_count}
    END

Verify Cart Line Total
    [Documentation]    Verifies that the product line total is displayed in the shopping cart
    Wait Until Element Is Visible    ${CART_LINE_TOTAL}    ${TIMEOUT}
    ${initial_total}=    Get Text    ${CART_LINE_TOTAL}
    RETURN    ${initial_total}

Increase Product Quantity In Cart
    [Documentation]    Increases the product quantity in the shopping cart
    Wait Until Element Is Visible    ${CART_PRODUCT_QUANTITY}    ${TIMEOUT}
    ${current_quantity}=    Get Value    ${CART_PRODUCT_QUANTITY}
    ${new_quantity}=    Evaluate    int(${current_quantity}) + 1
    Press Keys    ${CART_PRODUCT_QUANTITY}    ARROW_UP
    RETURN    ${new_quantity}

Remove Product From Cart
    [Documentation]    Removes a product from the shopping cart
    ${product_name}=    Get Text    ${CART_PRODUCT_NAME}
    Wait Until Element Is Visible    ${CART_DELETE_BUTTON}    ${TIMEOUT}
    Click Element    ${CART_DELETE_BUTTON}
    RETURN    ${product_name}

Verify Product Is Removed From Cart
    [Arguments]    ${product_name}
    [Documentation]    Verifies that the removed product is no longer displayed in the shopping cart
    Wait Until Page Does Not Contain Element
    ...    xpath=//*[@data-cy="cart-line-name" and normalize-space(.)="${product_name}"]
    ...    ${TIMEOUT}
    
Decrease Product Quantity In Cart
    [Documentation]    Decreases the product quantity in the shopping cart
    ${current_quantity}=    Get Value    ${CART_PRODUCT_QUANTITY}
    Press Keys    ${CART_PRODUCT_QUANTITY}    ARROW_DOWN
    ${expected_quantity}=    Evaluate    int(${current_quantity}) - 1
    RETURN    ${expected_quantity}

Verify Shopping Cart Is Empty
    [Documentation]    Verifies that no product remains in the shopping cart
    ${product_count}=    Get Element Count    ${CART_PRODUCT_NAME}
    Should Be Equal As Integers    ${product_count}    0

Cart Delete Button Count Should Be
    [Arguments]    ${expected_count}
    ${actual_count}=    Get Element Count    ${CART_DELETE_BUTTON}
    Should Be Equal As Integers    ${actual_count}    ${expected_count}

Verify Checkout Is Available
    [Documentation]    Verifies that checkout is available for a non-empty shopping cart
    Wait Until Element Is Visible    ${CHECKOUT_BUTTON}    ${TIMEOUT}
    Element Should Be Enabled    ${CHECKOUT_BUTTON}

Fill Checkout Form
    [Documentation]    Fills in the checkout form with valid customer information
     Wait Until Element Is Visible    ${CHECKOUT_LASTNAME}    ${TIMEOUT}
    Input Text    ${CHECKOUT_LASTNAME}    Test
    Input Text    ${CHECKOUT_FIRSTNAME}    User
    Input Text    ${CHECKOUT_ADDRESS}    1 rue de Test
    Input Text    ${CHECKOUT_ZIPCODE}    75001
    Input Text    ${CHECKOUT_CITY}    Paris

Prepare Empty Shopping Cart
    [Documentation]    Opens the cart and removes all existing products
    Open Cart
    Clear Shopping Cart
    
Start With Empty Cart
    [Documentation]    Opens the website, logs in, and prepares an empty shopping cart
    Open EcoBlissBath Website
    Login As Valid User
    Prepare Empty Shopping Cart

Add First Product From Homepage
    [Documentation]    Navigates to the homepage and adds the first product to the cart
    Go To    ${URL}
    Add First Product To Cart

Verify Product Quantity In Cart Is
    [Documentation]    Verifies that the cart product quantity matches the expected value
    [Arguments]    ${expected_quantity}
    Wait Until Element Is Visible    ${CART_PRODUCT_QUANTITY}    ${TIMEOUT}
    Textfield Value Should Be    ${CART_PRODUCT_QUANTITY}    ${expected_quantity}

Attempt To Decrease Product Quantity Below One
    [Documentation]    Attempts to decrease the cart product quantity below the minimum of one
    Press Keys    ${CART_PRODUCT_QUANTITY}    ARROW_DOWN

Submit Checkout Order
    [Documentation]    Submits the checkout form
    Click Element    ${CHECKOUT_BUTTON}

Verify Order Confirmation Page
    [Documentation]    Verifies that the user is redirected to the order confirmation page
    Wait Until Location Is    ${URL}/#/confirmation    ${TIMEOUT}

Convert Euro Price To Number
    [Documentation]    Converts a formatted euro price into a numeric value
    [Arguments]    ${price}
    ${clean_price}=    Evaluate    $price.replace("€", "").replace(" ", "").replace(",", ".")
    ${amount}=    Evaluate    float($clean_price)
    RETURN    ${amount}

Cart Line Total Should Be
    [Documentation]    Verifies that the cart line total matches the expected amount
    [Arguments]    ${expected_total}
    ${displayed_price}=    Get Text    ${CART_LINE_TOTAL}
    ${actual_total}=    Convert Euro Price To Number    ${displayed_price}
    Should Be Equal As Numbers    ${actual_total}    ${expected_total}

Wait Until Cart Line Total Is
    [Documentation]    Waits until the cart line total matches the expected amount
    [Arguments]    ${expected_total}
    Wait Until Keyword Succeeds
    ...    ${TIMEOUT}
    ...    200ms
    ...    Cart Line Total Should Be    ${expected_total}

Verify Checkout Required Fields Are Invalid
    [Documentation]    Verifies that all required checkout fields are marked as invalid.
    FOR    ${field}    IN    lastname    firstname    address    zipCode    city
        Wait Until Page Contains Element    css=label[for="${field}"].error    ${TIMEOUT}
    END

Clear Checkout Field
    [Documentation]    Clears a checkout field using keyboard input.
    [Arguments]    ${locator}
    Click Element    ${locator}
    Press Keys    ${locator}    CTRL+A+BACKSPACE

Verify Checkout Zip Code Is Invalid
    [Documentation]    Verifies that the checkout zip code is marked as invalid.
    Wait Until Page Contains Element    css=label[for="zipCode"].error    ${TIMEOUT}

Verify Order Is Rejected With Invalid Zip Code
    [Documentation]    Verifies that checkout rejects an invalid zip code.
    [Arguments]    ${zip_code}
    Add First Product From Homepage
    Open Cart
    Fill Checkout Form
    Clear Checkout Field    ${CHECKOUT_ZIPCODE}
    Input Text    ${CHECKOUT_ZIPCODE}    ${zip_code}
    Submit Checkout Order
    Verify Checkout Zip Code Is Invalid
    Location Should Be    ${URL}/#/cart

Open First Available Product
    [Documentation]    Opens the first catalog product with positive stock.
    Go To    ${URL}/#/products
    Wait Until Element Is Visible    ${PRODUCT_LIST_ITEM}    ${TIMEOUT}

    ${count}=    Get Element Count    ${PRODUCT_LIST_LINK}

    FOR    ${index}    IN RANGE    ${count}
        Go To    ${URL}/#/products
        Wait Until Element Is Visible    ${PRODUCT_LIST_ITEM}    ${TIMEOUT}

        @{links}=    Get WebElements    ${PRODUCT_LIST_LINK}
        Click Element    ${links}[${index}]

        Wait Until Element Is Visible    ${PRODUCT_STOCK}    ${TIMEOUT}
        ${stock_text}=    Get Text    ${PRODUCT_STOCK}
        ${stock}=    Evaluate    int($stock_text.split()[0])

        IF    ${stock} > 0
            ${product_name}=    Get Text    ${PRODUCT_DETAIL_NAME}
            ${product_url}=    Get Location
            RETURN    ${product_name}    ${product_url}
        END
    END

    Skip    No product with positive stock is available for this test.

Enter Product Quantity
    [Arguments]    ${quantity}
    Clear Element Text    ${PRODUCT_QUANTITY}
    Input Text    ${PRODUCT_QUANTITY}    ${quantity}

Attempt To Add Product To Cart
    Click Element    ${ADD_TO_CART_BUTTON}

Verify Product Was Not Added To Cart
    [Arguments]    ${product_name}    ${product_url}
    Location Should Be    ${product_url}
    Go To    ${URL}/#/cart
    Page Should Not Contain    ${product_name}

Verify Zero Quantity Is Rejected
    [Arguments]    ${product_name}    ${product_url}

    ${status}    ${message}=    Run Keyword And Ignore Error
    ...    Wait Until Location Is    ${URL}/#/cart    ${TIMEOUT}

    Should Be Equal As Strings    ${status}    FAIL
    ...    BUG: A quantity of zero was accepted and the user was redirected to the cart.

    Verify Product Was Not Added To Cart    ${product_name}    ${product_url}

Add Another Available Product To Cart
    [Documentation]    Adds an available product different from the first one.
    [Arguments]    ${first_product_name}

    Wait Until Element Is Visible    ${NAV_PRODUCTS_LINK}    ${TIMEOUT}
    Click Element    ${NAV_PRODUCTS_LINK}

    Wait Until Element Is Visible    css:body    ${TIMEOUT}

    Wait Until Element Is Visible    ${PRODUCT_LIST_ITEM}    ${TIMEOUT}

    ${count}=    Get Element Count    ${PRODUCT_LIST_LINK}

    FOR    ${index}    IN RANGE    ${count}
        Go To    ${URL}/#/products
        Wait Until Element Is Visible    ${PRODUCT_LIST_ITEM}    ${TIMEOUT}

        @{links}=    Get WebElements    ${PRODUCT_LIST_LINK}
        Click Element    ${links}[${index}]

        Wait Until Element Is Visible    ${PRODUCT_STOCK}    ${TIMEOUT}
        ${stock_text}=    Get Text    ${PRODUCT_STOCK}
        ${stock}=    Evaluate    int($stock_text.split()[0])
        ${product_name}=    Get Text    ${PRODUCT_DETAIL_NAME}

        IF    ${stock} > 0 and $product_name != $first_product_name
            Wait Until Element Is Visible    ${ADD_TO_CART_BUTTON}    ${TIMEOUT}
            Element Should Be Enabled    ${ADD_TO_CART_BUTTON}
            Click Button    ${ADD_TO_CART_BUTTON}
            RETURN    ${product_name}
        END
    END

    Skip    No second distinct product with positive stock is available.

Verify Cart Total Equals Sum Of Line Totals
    [Documentation]    Verifies that the cart total equals the sum of its two line totals.
    Wait Until Element Is Visible    ${CART_TOTAL}    ${TIMEOUT}
    ${count}=    Get Element Count    ${CART_LINE}
    Should Be Equal As Integers    ${count}    2

    @{line_elements}=    Get WebElements    ${CART_LINE_TOTAL}
    ${sum}=    Evaluate    __import__('decimal').Decimal('0')

    FOR    ${element}    IN    @{line_elements}
        ${text}=    Get Text    ${element}
        ${amount}=    Evaluate    __import__('decimal').Decimal(''.join(c for c in $text if c.isdigit() or c in ',.').replace(',', '.'))
        ${sum}=    Evaluate    $sum + $amount
    END

    ${total_text}=    Get Text    ${CART_TOTAL}
    ${actual_total}=    Evaluate    __import__('decimal').Decimal(''.join(c for c in $total_text if c.isdigit() or c in ',.').replace(',', '.'))

    Should Be Equal    ${actual_total}    ${sum}