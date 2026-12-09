*** Settings ***
Documentation       Centralized UI locators for the EcoBlissBath application.


*** Variables ***
${HOME_TITLE}               EcoBlissBath
${HOME_LOGO}    xpath=//a[@data-cy='nav-link-home-logo']/img
${HOME_BROWSE_PRODUCTS_BUTTON}    css:app-home header button
${CATALOG_PRODUCT_CARD}          css:[data-cy="product"]
${PRODUCT_CARD}    css:[data-cy="product-home"]
${PRODUCT_DETAILS_LINK}      css:[data-cy="product-home-link"]
${PRODUCT_STOCK}    css:[data-cy="detail-product-stock"]
${PRODUCT_QUANTITY}    css:[data-cy="detail-product-quantity"]
${ADD_TO_CART_BUTTON}        css:[data-cy="detail-product-add"]
${CART_ICON}    css:[data-cy="nav-link-cart"]
${CHECKOUT_BUTTON}          css:[data-cy="cart-submit"]
${LOGIN_LINK}    css:[data-cy="nav-link-login"]
${LOGOUT_LINK}    xpath=//a[@data-cy='nav-link-logout']
${LOGIN_ERROR_MESSAGE}    css:[data-cy="login-errors"]
${LOGIN_FORM}               css:[data-cy="login-form"]
${LOGIN_USERNAME_INPUT}     css:[data-cy="login-input-username"]
${LOGIN_PASSWORD_INPUT}     css:[data-cy="login-input-password"]
${LOGIN_SUBMIT_BUTTON}      css:[data-cy="login-submit"]
${LOGIN_REGISTER_LINK}      css:[data-cy="login-form"] a[href="#/register"]
${CART_PRODUCT_NAME}    css:[data-cy="cart-line-name"]
${CART_PRODUCT_QUANTITY}    css:[data-cy="cart-line-quantity"]
${CART_DELETE_BUTTON}    css:[data-cy="cart-line-delete"]
${CART_LINE_TOTAL}    css:[data-cy="cart-line-total"]
${CART_LINE}    css:[data-cy="cart-line"]
${CART_TOTAL}    css:[data-cy="cart-total"]
${EMPTY_CART_SECTION}    css:[data-cy="cart-empty"]
${CHECKOUT_LASTNAME}     css:[data-cy="cart-input-lastname"]
${CHECKOUT_FIRSTNAME}    css:[data-cy="cart-input-firstname"]
${CHECKOUT_ADDRESS}      css:[data-cy="cart-input-address"]
${CHECKOUT_ZIPCODE}      css:[data-cy="cart-input-zipcode"]
${CHECKOUT_CITY}         css:[data-cy="cart-input-city"]