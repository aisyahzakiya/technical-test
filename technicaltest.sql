WITH exact_match AS (
    SELECT
        A.orderid AS a_orderid,
        A.outlet AS a_outlet,
        A.paymentchannel AS a_paymentchannel,
        A.salesamount AS a_salesamount,
        A.amount AS a_amount,

        B.orderid AS b_orderid,
        B.outlet AS b_outlet,
        B.paymentchannel AS b_paymentchannel,
        B.salesamount AS b_salesamount,
        B.amount AS b_amount
    FROM table_a A
    JOIN table_b B
      ON A.outlet = B.outlet
     AND A.paymentchannel = B.paymentchannel
     AND A.salesamount = B.salesamount
     AND A.amount = B.amount
),

fuzzy_match AS (
    SELECT
        A.orderid AS a_orderid,
        A.outlet AS a_outlet,
        A.paymentchannel AS a_paymentchannel,
        A.salesamount AS a_salesamount,
        A.amount AS a_amount,

        B.orderid AS b_orderid,
        B.outlet AS b_outlet,
        B.paymentchannel AS b_paymentchannel,
        B.salesamount AS b_salesamount,
        B.amount AS b_amount,

        ROW_NUMBER() OVER (
            PARTITION BY A.orderid
            ORDER BY ABS(A.amount - B.amount)
        ) AS rn
    FROM table_a A
    JOIN table_b B
      ON A.outlet = B.outlet
     AND A.paymentchannel = B.paymentchannel
     AND A.salesamount = B.salesamount
    WHERE NOT EXISTS (
        SELECT 1
        FROM exact_match E
        WHERE E.a_orderid = A.orderid
           OR E.b_orderid = B.orderid
    )
)

SELECT *
FROM exact_match

UNION ALL

SELECT
    a_orderid, a_outlet, a_paymentchannel, a_salesamount, a_amount,
    b_orderid, b_outlet, b_paymentchannel, b_salesamount, b_amount
FROM fuzzy_match
WHERE rn = 1;
