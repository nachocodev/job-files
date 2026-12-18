create view VW_INVENTORY_SEARCH_NEW as
SELECT
    A.inventory_num,
    A.po_num,
    A.pre_itemization_yn,
    A.item_dt,
    A.item_qty,
    (SELECT COUNT(*)
       FROM TBP_ORDER D
       JOIN TBP_ORDER_INVENTORY E
         ON D.ORDER_NUM = E.ORDER_NUM
      WHERE E.INVENTORY_NUM = A.INVENTORY_NUM) AS quantity_sold,
    A.mfg_nm,
    REPLACE(REPLACE(A.model_num, '"', ''), '''', '') AS model_num,
    A.serial_num,
    A.item_capacity,
    A.item_nm,
    A.item_electric,
    A.item_note,
    A.item_price,
    A.item_width,
    A.item_height,
    A.item_length,
    A.item_weight,
    A.item_aisle,
    A.item_bay,
    A.item_type,
    A.item_keyword,
    A.markdown_type,
    A.category_type,
    C.sub_category_type,
    A.material_type,
    A.print_yn,
    A.ship_seq,
    A.item_status,
    A.ebay_status,
    A.insert_id,
    A.insert_dt,
    A.update_id,
    A.update_dt,
    (NVL(A.stock_qty, 0)
     - NVL(A.lost_qty, 0)
     - NVL(A.wfp_qty, 0)
     - NVL(A.ebay_stock_qty, 0)) AS stock_qty,
    A.special_yn,
    A.special_price,
    A.special_original_price,
    A.lost_qty,
    A.markdown_dt,
    A.new_used_type,
    A.make_year,
    A.print_note,
    A.eco_view_cnt,
    sf_eco_inventory_thumb(A.inventory_num)     AS thumb_image,
    sf_eco_inventory_thumb_seo(A.inventory_num) AS thumb_image_seo,
    NVL(A.stock_qty, 0)
      - NVL(A.lost_qty, 0)
      - NVL(A.wfp_qty, 0)
      - NVL(A.ebay_stock_qty, 0) AS web_qty,

    -- ORIGINAL_PRICE (earliest historical price, formatted)
    TO_CHAR(
        (
        	SELECT MAX(H.item_price)
            FROM HGR.TBP_INVENTORY_PRICE_HISTORY H
            	WHERE H.item_price IS NOT NULL
                 AND H.inventory_num = A.inventory_num
        ),
        'FM' || CHR(36) || '999,999,999.00'
    ) AS original_price,

    -- PREV_WEB_PRICE (numeric)
    CASE
        WHEN A.special_yn = '1'
            THEN A.special_original_price
        WHEN A.special_yn <> '1' AND B.before_price > A.item_price
            THEN B.before_price
    END AS prev_web_price,

    -- PREV_WEB_PRICE_MASK
    TO_CHAR(
        CASE
            WHEN A.special_yn = '1'
                THEN A.special_original_price
            WHEN A.special_yn <> '1' AND B.before_price > A.item_price
                THEN B.before_price
        END,
        'FM' || CHR(36) || '999,999,999.00'
    ) AS prev_web_price_mask,

    NVL(DECODE(A.special_yn, '1', A.special_price, A.item_price), 0) AS web_price,
    DECODE(
        NVL(DECODE(A.special_yn, '1', A.special_price, A.item_price), 0),
        0, 'N/A',
        TO_CHAR(
            DECODE(A.special_yn, '1', A.special_price, A.item_price),
            'FM' || CHR(36) || '999,999,999.00'
        )
    ) AS web_price_mask,

    A.asset_num,
    A.item_location,
    A.ebay_shipping_weight,
    A.item_sale_type,
    A.image_change_dt,
    A.web_item_dt,
    NVL(C.brand, 'H')              AS brand,
    NVL(C.por_yn, 0)               AS por_yn,
    NVL(C.exclude_from_sale_yn, 0) AS exclude_from_sale_yn,
    NVL(C.strike_price, 0)         AS strike_price,
    NVL(C.buyer_comm_rate, 0)      AS buyer_comm_rate,
    C.unit_cost,
    C.video_url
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
  AND TRIM(A.item_aisle) NOT IN ('KT', 'RT')
  AND (
        (A.special_yn = '1' AND A.special_price > 0)
        OR (A.special_yn <> '1' AND A.item_price > 0)
      )
  AND A.item_type NOT IN ('02','03','06','07','08','09')
/

