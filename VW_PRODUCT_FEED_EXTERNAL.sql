create view VW_PRODUCT_FEED_EXTERNAL as
SELECT
    A.inventory_num,
    A.item_nm,
    A.item_note,
    A.mfg_nm,
    REPLACE(REPLACE(A.model_num, '"', ''), '''', '') AS model_num,
    A.serial_num,
    A.make_year,
    A.item_capacity,
    A.item_weight,
    A.item_width,
    A.item_height,
    A.item_length,
    A.category_type,
    C.sub_category_type,
    A.item_type,
    A.new_used_type,
    (NVL(A.stock_qty, 0)
     - NVL(A.lost_qty, 0)
     - NVL(A.wfp_qty, 0)
     - NVL(A.ebay_stock_qty, 0)) AS web_qty,
    (SELECT COUNT(*)
       FROM TBP_ORDER D
       JOIN TBP_ORDER_INVENTORY E
         ON D.ORDER_NUM = E.ORDER_NUM
      WHERE E.INVENTORY_NUM = A.INVENTORY_NUM) AS quantity_sold,
    NVL(DECODE(A.special_yn, '1', A.special_price, A.item_price), 0) AS web_price,
    DECODE(
        NVL(DECODE(A.special_yn, '1', A.special_price, A.item_price), 0),
        0, 'N/A',
        TO_CHAR(
            DECODE(A.special_yn, '1', A.special_price, A.item_price),
            'FM' || CHR(36) || '999,999,999.00'
        )
    ) AS web_price_mask,
    TO_CHAR(
        (
        	SELECT MAX(H.item_price)
            FROM HGR.TBP_INVENTORY_PRICE_HISTORY H
            	WHERE H.item_price IS NOT NULL
                 AND H.inventory_num = A.inventory_num
        ),
        'FM' || CHR(36) || '999,999,999.00'
    ) AS original_price,
    CASE
        WHEN A.special_yn = '1'
            THEN A.special_original_price
        WHEN A.special_yn <> '1' AND B.before_price > A.item_price
            THEN B.before_price
    END AS prev_web_price,
    TO_CHAR(
        CASE
            WHEN A.special_yn = '1'
                THEN A.special_original_price
            WHEN A.special_yn <> '1' AND B.before_price > A.item_price
                THEN B.before_price
        END,
        'FM' || CHR(36) || '999,999,999.00'
    ) AS prev_web_price_mask,
    A.image_change_dt,
    A.web_item_dt,
    C.video_url,
    NVL(C.brand, 'H') AS brand,
    A.item_location
FROM TBP_INVENTORY A
JOIN TBP_INVENTORY_BEFORE_PRICE B
  ON A.inventory_num = B.inventory_num
LEFT JOIN TBP_INVENTORY_EXT C
  ON A.inventory_num = C.inventory_num
WHERE A.item_status = '2'
  AND C.brand IN (
        SELECT code_cd
        FROM TBP_CODE
        WHERE high_cd = '00155'
          AND use_yn = '1'
      )
  AND (NVL(A.stock_qty, 0)
       - NVL(A.lost_qty, 0)
       - NVL(A.wfp_qty, 0)
       - NVL(A.ebay_stock_qty, 0)) > 0
  AND A.ebay_status IN ('1', '2')
  AND A.item_aisle NOT IN ('KT', 'RT')
  AND (
        (A.special_yn = '1' AND A.special_price > 0)
        OR (A.special_yn <> '1' AND A.item_price > 0)
      )
  AND A.item_type NOT IN ('02','03','06','07','08','09')
/

