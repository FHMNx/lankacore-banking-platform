package com.lankacore.account.dto;

import com.lankacore.account.enums.AccountType;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;

import java.math.BigDecimal;
import java.util.UUID;

public class CreateAccountRequest {

    @NotNull(message = "Customer ID is required")
    UUID customerId;

    @NotNull(message = "Account type is required")
    AccountType accountType;

    @Pattern(regexp = "^[A-Z]{3}$", message = "Currency must be a 3-letter uppercase ISO code (e.g., LKR, USD)")
    String currency;

    @DecimalMin(value = "0.0", inclusive = false, message = "Initial deposit must be greater than zero")
    @Digits(integer = 15, fraction = 4, message = "Initial deposit must have up to 15 integer digits and 4 decimal places")
    BigDecimal initialDeposit;
}
