SELECT X.ACC_DT, X.ACC_TIME, X.ACC_SEQ, X.ACCOUNT_NM, X.DEBIT_AMT, X.CREDIT_AMT, X.PO_NUM, X.INS_TYPE, X.ORDER_NUM, X.INVENTORY_NUM, X.ITEM_DT
                    			  , SF_GET_USERNM(Y.SALESMAN_ID) AS SALESMAN_NM
                    			  , SF_GET_CODENM('00083',Y.SALE_TYPE) AS SALES_TYPE
                    			  , Y.PAYMENT_TYPE
                    			  , SF_GET_CODENM('00079',Y.PAYMENT_TYPE) AS PAYMENT_NM
                    			  , (SELECT CASE WHEN INSERT_DT IS NULL THEN NULL ELSE TO_CHAR(INSERT_DT, 'MM/DD/YYYY')END FROM TBP_ORDER WHERE ORDER_NUM = X.ORDER_NUM) AS ORIGINATING_DT
                    			  , (SELECT TO_CHAR(INSERT_DT,'HH24:MI:SS') FROM TBP_ORDER WHERE ORDER_NUM = X.ORDER_NUM) AS ORIGINATING_TIME
                    			  , ( SELECT N.LOC_NM FROM TBP_INVENTORY M, TBP_LOCATION N WHERE M.ITEM_LOCATION = N.LOC_CD AND M.INVENTORY_NUM = X.INVENTORY_NUM ) AS LOCATION_NM
                    			  , SF_GET_CODENM('00154',CASE WHEN X.ACCOUNT_CD = '30501' THEN '02' ELSE X.ITEM_TYPE END) AS ITEM_TYPE_NM
                    			  , CASE WHEN X.ACCOUNT_CD IN ('30101', '30201', '30501', '30601') AND X.DEBIT_CREDIT_TYPE = '1' THEN X.DEBIT_AMT  - X.CREDIT_AMT
                    					  WHEN X.ACCOUNT_CD IN ('30101', '30201', '30501', '30601') AND X.DEBIT_CREDIT_TYPE = '2' THEN X.CREDIT_AMT - X.DEBIT_AMT
                    					  WHEN X.ACCOUNT_CD IN ('30301', '30401', '30701', '30801') AND X.DEBIT_CREDIT_TYPE = '1' THEN X.CREDIT_AMT - X.DEBIT_AMT
                    					  WHEN X.ACCOUNT_CD IN ('30301', '30401', '30701', '30801') AND X.DEBIT_CREDIT_TYPE = '2' THEN X.DEBIT_AMT  - X.CREDIT_AMT
                    				END AS TOTAL_AMT
                    			  , CASE WHEN X.ACCOUNT_CD IN ('40101','40102') AND X.DEBIT_CREDIT_TYPE = '1' THEN   X.DEBIT_AMT - X.CREDIT_AMT
                    					 WHEN X.ACCOUNT_CD IN ('40101','40102') AND X.DEBIT_CREDIT_TYPE = '2' THEN   X.CREDIT_AMT - X.DEBIT_AMT
                    				END AS TOTAL_COGS_AMT
                    			  , X.CATEGORY_TYPE_NM
                    			  , DECODE(Z.CUST_TYPE,'2',Z.COMPANY_NM,REPLACE(Y.ORDER_FIRST_NM || ' ' || Y.ORDER_MIDDLE_NM || ' ' || Y.ORDER_LAST_NM, '  ', ' ')) AS CUSTOMER_NM
                    			  , SF_GET_VENDORNM(X.COMP_CD) AS COMP_NM
                    		   FROM (
                    				 SELECT A.ACCOUNT_CD, B.DEBIT_CREDIT_TYPE, A.DEBIT_AMT, A.CREDIT_AMT
                    					  , SF_GET_ACCOUNTING_KEY_NM (A.ACC_SEQ, 'ORDER_NUM') AS ORDER_NUM
                    					  , CASE WHEN A.ACCOUNT_CD in('20901','20701','40101') THEN '' ELSE A.TRANSACTION_KEY2 END AS INVENTORY_NUM
                    					  , A.ACC_SEQ
                    					  , A.ACC_DT AS ACC_DT
                    					  , TO_CHAR(A.INSERT_DT,'HH24:MI:SS') AS ACC_TIME
                    					  , B.ACCOUNT_NM, A.PO_NUM, C.INS_TYPE
                    					  , DECODE(A.ACCOUNT_CD,'30101','1','30201','1','30301','2','30401','2','30501','3','30601','5','30701','4','30801','6') AS SORT_CD
                    					  , D.ITEM_TYPE
                                          , D.ITEM_DT AS ITEM_DT
                    					  , (SELECT CATEGORY_NM FROM TBP_CATEGORY WHERE CATEGORY_CD = D.CATEGORY_TYPE) AS CATEGORY_TYPE_NM
                    					  , C.COMP_CD
                    				   FROM TBP_ACCOUNTING A
                    				   JOIN TBP_ACCOUNT_CODE B ON A.ACCOUNT_CD = B.ACCOUNT_CD
                    				   LEFT JOIN TBP_PO C ON A.PO_NUM = C.PO_NUM
                    				   LEFT JOIN TBP_INVENTORY D ON A.TRANSACTION_KEY2 = D.INVENTORY_NUM
                    				  WHERE A.ACCOUNT_CD IN ('30101','30201','30301','30401','30501','30601','30701','30801','40101','40102')
                                        AND A.ACC_DT BETWEEN :V_START_DT AND :V_END_DT
                                            AND (:V_PO_NUM IS NULL OR C.PO_NUM = :V_PO_NUM)
                                            AND (:V_COMP_CD IS NULL OR C.COMP_CD = :V_COMP_CD)
                                            AND (:V_INS_TYPE IS NULL OR C.INS_TYPE = :V_INS_TYPE)
                                            AND (:V_LOC_CD IS NULL OR NVL(D.ITEM_LOCATION,'01') = :V_LOC_CD)
                                            AND (
                                                   :V_ITEM_TYPE IS NULL
                                                   OR (
                                                          :V_ITEM_TYPE = '02'
                                                      AND (
                                                             D.ITEM_TYPE = :V_ITEM_TYPE
                                                             OR A.ACCOUNT_CD = '30501'
                                                          )
                                                      )
                                                   OR (
                                                          :V_ITEM_TYPE <> '02'
                                                      AND D.ITEM_TYPE = :V_ITEM_TYPE
                                                      )
                                                )
                    			 ) X
                    			 LEFT OUTER JOIN TBP_ORDER Y ON X.ORDER_NUM = Y.ORDER_NUM
                    			 LEFT OUTER JOIN TBC_CUSTOMER Z ON Y.CUST_ID = Z.CUST_ID
                    			 WHERE 1=1
                                    AND (:V_SALE_TYPE IS NULL OR Y.SALE_TYPE = :V_SALE_TYPE)
                                    AND (:V_SALESMAN_ID IS NULL OR Y.SALESMAN_ID = :V_SALESMAN_ID)
                                    AND (:V_CUSTOMER_NM IS NULL OR UPPER(REPLACE(DECODE(Z.CUST_TYPE,'2',Z.COMPANY_NM,REPLACE(Y.ORDER_FIRST_NM || ' ' || Y.ORDER_MIDDLE_NM || ' ' || Y.ORDER_LAST_NM, '  ', ' ')),' ','')) LIKE '%' || REPLACE(UPPER(:V_CUSTOMER_NM),' ','') || '%')
                                    AND (:V_PAYMENT_TYPE IS NULL OR Y.PAYMENT_TYPE = :V_PAYMENT_TYPE)
                            ORDER BY X.SORT_CD, X.ACC_SEQ;