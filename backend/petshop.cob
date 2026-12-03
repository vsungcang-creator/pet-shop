IDENTIFICATION DIVISION.
PROGRAM-ID. PETSHOP.

DATA DIVISION.

WORKING-STORAGE SECTION.

01 CHOICE             PIC 99 VALUE 0.
01 ITEM-CHOICE        PIC 99 VALUE 0.
01 ITEM-QTY           PIC 99 VALUE 0.

01 ITEM-PRICE         PIC 9(5)V99 VALUE 0.
01 ITEM-TOTAL         PIC 9(6)V99 VALUE 0.

01 GRAND-TOTAL        PIC 9(7)V99 VALUE 0.
01 PAYMENT            PIC 9(7)V99 VALUE 0.
01 CHANGE-DUE         PIC 9(7)V99 VALUE 0.

01 DISPLAY-AMOUNT     PIC ZZ,ZZZ,ZZ9.99.
01 DISPLAY-TOTAL      PIC ZZ,ZZZ,ZZ9.99.
01 DISPLAY-CHANGE     PIC ZZ,ZZZ,ZZ9.99.

01 CART-COUNT         PIC 99 VALUE 0.
01 IDX                PIC 99 VALUE 0.
01 REMOVE-NUM         PIC 99 VALUE 0.

01 ITEM-NAME          PIC X(30).

01 SHOPPING-CART.
   05 CART-ITEM OCCURS 20 TIMES.
      10 CART-NAME    PIC X(30).
      10 CART-QTY     PIC 99.
      10 CART-PRICE   PIC 9(5)V99.
      10 CART-TOTAL   PIC 9(6)V99.

PROCEDURE DIVISION.

MAIN-PROGRAM.

    PERFORM UNTIL CHOICE = 7

        DISPLAY " "
        DISPLAY "=========================================="
        DISPLAY " PAWS-BITE PET SHOP & GROOMING SERVICES"
        DISPLAY "=========================================="
        DISPLAY "1. VIEW PRODUCTS & SERVICES"
        DISPLAY "2. ADD ITEM TO CART"
        DISPLAY "3. VIEW CART"
        DISPLAY "4. REMOVE ITEM FROM CART"
        DISPLAY "5. CHECKOUT"
        DISPLAY "7. EXIT"
        DISPLAY "=========================================="
        DISPLAY "ENTER CHOICE: " WITH NO ADVANCING

        ACCEPT CHOICE

        EVALUATE CHOICE

            WHEN 1
                PERFORM VIEW-MENU

            WHEN 2
                PERFORM ADD-ITEM

            WHEN 3
                PERFORM VIEW-CART

            WHEN 4
                PERFORM REMOVE-ITEM

            WHEN 5
                PERFORM CHECKOUT

            WHEN 7
                DISPLAY "THANK YOU FOR VISITING!"

            WHEN OTHER
                DISPLAY "INVALID CHOICE."

        END-EVALUATE

    END-PERFORM

    STOP RUN.

VIEW-MENU.

    DISPLAY " "
    DISPLAY "========== PRODUCTS =========="
    DISPLAY "1. FULL PET GROOMING      PHP 600.00"
    DISPLAY "2. PREMIUM DOG FOOD       PHP 350.00"
    DISPLAY "3. PREMIUM CAT FOOD       PHP 500.00"
    DISPLAY "4. SHAMPOO & BATH         PHP 300.00"
    DISPLAY "5. PET CHEW TOY           PHP 150.00"
    DISPLAY "6. MULTI-VITAMINS         PHP 850.00"

    DISPLAY " "
    DISPLAY "====== PET BOARDING ======"
    DISPLAY "7. DAYCARE (1 DAY)        PHP 700.00"
    DISPLAY "8. OVERNIGHT BOARDING     PHP1200.00"

    DISPLAY " "
    DISPLAY "===== VETERINARY SERVICES ====="
    DISPLAY "9. GENERAL CHECKUP        PHP 500.00"
    DISPLAY "10. ANTI-RABIES VACCINE   PHP 800.00"
    DISPLAY "11. DEWORMING             PHP 450.00"

    DISPLAY "===============================".

ADD-ITEM.

    PERFORM VIEW-MENU

    DISPLAY "ENTER ITEM NUMBER: "
        WITH NO ADVANCING
    ACCEPT ITEM-CHOICE

    MOVE 0 TO ITEM-PRICE
    MOVE SPACES TO ITEM-NAME

    EVALUATE ITEM-CHOICE

        WHEN 1
            MOVE 600.00 TO ITEM-PRICE
            MOVE "FULL PET GROOMING"
                TO ITEM-NAME

        WHEN 2
            MOVE 350.00 TO ITEM-PRICE
            MOVE "PREMIUM DOG FOOD"
                TO ITEM-NAME

        WHEN 3
            MOVE 500.00 TO ITEM-PRICE
            MOVE "PREMIUM CAT FOOD"
                TO ITEM-NAME

        WHEN 4
            MOVE 300.00 TO ITEM-PRICE
            MOVE "SHAMPOO & BATH"
                TO ITEM-NAME

        WHEN 5
            MOVE 150.00 TO ITEM-PRICE
            MOVE "PET CHEW TOY"
                TO ITEM-NAME

        WHEN 6
            MOVE 850.00 TO ITEM-PRICE
            MOVE "MULTI-VITAMINS"
                TO ITEM-NAME

        WHEN 7
            MOVE 700.00 TO ITEM-PRICE
            MOVE "DAYCARE SERVICE"
                TO ITEM-NAME

        WHEN 8
            MOVE 1200.00 TO ITEM-PRICE
            MOVE "OVERNIGHT BOARDING"
                TO ITEM-NAME

        WHEN 9
            MOVE 500.00 TO ITEM-PRICE
            MOVE "GENERAL CHECKUP"
                TO ITEM-NAME

        WHEN 10
            MOVE 800.00 TO ITEM-PRICE
            MOVE "ANTI-RABIES VACCINE"
                TO ITEM-NAME

        WHEN 11
            MOVE 450.00 TO ITEM-PRICE
            MOVE "DEWORMING"
                TO ITEM-NAME

        WHEN OTHER
            DISPLAY "INVALID ITEM."
    END-EVALUATE

    IF ITEM-PRICE > 0

        DISPLAY "ENTER QUANTITY: "
            WITH NO ADVANCING
        ACCEPT ITEM-QTY

        COMPUTE ITEM-TOTAL =
            ITEM-PRICE * ITEM-QTY

        ADD ITEM-TOTAL TO GRAND-TOTAL

        ADD 1 TO CART-COUNT

        MOVE ITEM-NAME
            TO CART-NAME(CART-COUNT)

        MOVE ITEM-QTY
            TO CART-QTY(CART-COUNT)

        MOVE ITEM-PRICE
            TO CART-PRICE(CART-COUNT)

        MOVE ITEM-TOTAL
            TO CART-TOTAL(CART-COUNT)

        MOVE ITEM-TOTAL TO DISPLAY-AMOUNT

        DISPLAY "ADDED TO CART."
        DISPLAY "ITEM TOTAL: PHP "
            DISPLAY-AMOUNT

    END-IF.

VIEW-CART.

    DISPLAY " "
    DISPLAY "=========== CART ==========="

    IF CART-COUNT = 0

        DISPLAY "CART IS EMPTY."

    ELSE

        PERFORM VARYING IDX
            FROM 1 BY 1
            UNTIL IDX > CART-COUNT

            DISPLAY IDX ". "
                CART-NAME(IDX)

            DISPLAY "   QTY: "
                CART-QTY(IDX)

            MOVE CART-TOTAL(IDX)
                TO DISPLAY-AMOUNT

            DISPLAY "   AMOUNT: PHP "
                DISPLAY-AMOUNT

            DISPLAY
            "-----------------------------"

        END-PERFORM

        MOVE GRAND-TOTAL TO DISPLAY-TOTAL

        DISPLAY "TOTAL: PHP "
            DISPLAY-TOTAL

    END-IF.

REMOVE-ITEM.

    IF CART-COUNT = 0

        DISPLAY "CART IS EMPTY."

    ELSE

        PERFORM VIEW-CART

        DISPLAY "ENTER ITEM NUMBER TO REMOVE: "
            WITH NO ADVANCING

        ACCEPT REMOVE-NUM

        IF REMOVE-NUM >= 1
           AND REMOVE-NUM <= CART-COUNT

           SUBTRACT CART-TOTAL(REMOVE-NUM)
               FROM GRAND-TOTAL

           PERFORM VARYING IDX
               FROM REMOVE-NUM BY 1
               UNTIL IDX >= CART-COUNT

               MOVE CART-NAME(IDX + 1)
                   TO CART-NAME(IDX)

               MOVE CART-QTY(IDX + 1)
                   TO CART-QTY(IDX)

               MOVE CART-PRICE(IDX + 1)
                   TO CART-PRICE(IDX)

               MOVE CART-TOTAL(IDX + 1)
                   TO CART-TOTAL(IDX)

           END-PERFORM

           SUBTRACT 1 FROM CART-COUNT

           DISPLAY "ITEM REMOVED."

        ELSE

           DISPLAY "INVALID NUMBER."

        END-IF

    END-IF.

CHECKOUT.

    DISPLAY " "
    DISPLAY "============= RECEIPT ============="

    IF CART-COUNT = 0

        DISPLAY "NO ITEMS IN CART."

    ELSE

        PERFORM VARYING IDX
            FROM 1 BY 1
            UNTIL IDX > CART-COUNT

            DISPLAY IDX ". "
                    CART-NAME(IDX)

            DISPLAY "   QTY: "
                    CART-QTY(IDX)

            MOVE CART-TOTAL(IDX)
                TO DISPLAY-AMOUNT

            DISPLAY "   PHP "
                    DISPLAY-AMOUNT

            DISPLAY
            "-----------------------------"

        END-PERFORM

        MOVE GRAND-TOTAL
            TO DISPLAY-TOTAL

        DISPLAY "TOTAL BILL: PHP "
                DISPLAY-TOTAL

        DISPLAY "ENTER PAYMENT: PHP "
            WITH NO ADVANCING

        ACCEPT PAYMENT

        IF PAYMENT >= GRAND-TOTAL

            COMPUTE CHANGE-DUE =
                PAYMENT - GRAND-TOTAL

            MOVE CHANGE-DUE
                TO DISPLAY-CHANGE

            DISPLAY " "
            DISPLAY "PAYMENT SUCCESSFUL!"
            DISPLAY "CHANGE: PHP "
                    DISPLAY-CHANGE

            MOVE 0 TO GRAND-TOTAL
            MOVE 0 TO CART-COUNT

            DISPLAY "THANK YOU FOR VISITING!"

        ELSE

            DISPLAY "INSUFFICIENT PAYMENT."

        END-IF

    END-IF.  
    