
SELECT A.CODE_CD AS TAX_STATE, A.CODE_NM AS TAX_STATE_NM, NVL(B.SALE_AMT,0) AS SALE_AMT
                                , NVL(B.RETURN_AMT,0) AS RETURN_AMT, NVL(B.TAX_AMT,0) AS TAX_AMT
                            FROM (  SELECT CODE_CD, CODE_NM, SORT_CD
                                    FROM TBP_CODE
                                    WHERE HIGH_CD = '00006') A
                               , (  SELECT TAX_STATE
                                        , SUM(CASE WHEN ACCOUNT_CD IN ('30101','30201') THEN DECODE(SF_GET_DEBIT_CREDIT_TYPE(ACCOUNT_CD),'1',DEBIT_AMT - CREDIT_AMT,'2',CREDIT_AMT - DEBIT_AMT) END) AS SALE_AMT
                                        , SUM(CASE WHEN ACCOUNT_CD IN ('30301','30401') THEN DECODE(SF_GET_DEBIT_CREDIT_TYPE(ACCOUNT_CD),'1',DEBIT_AMT - CREDIT_AMT,'2',CREDIT_AMT - DEBIT_AMT) END) AS RETURN_AMT
                                        , SUM(CASE WHEN ACCOUNT_CD = '30901' THEN DECODE(SF_GET_DEBIT_CREDIT_TYPE(ACCOUNT_CD),'1',DEBIT_AMT - CREDIT_AMT,'2',CREDIT_AMT - DEBIT_AMT) END) AS TAX_AMT
                                    FROM TBP_ACCOUNTING
                                    WHERE TAX_STATE IS NOT NULL
                                        AND ACC_DT BETWEEN :V_START_DT AND :V_END_DT
                                    GROUP BY TAX_STATE
                                ) B
                            WHERE A.CODE_CD = B.TAX_STATE(+)
                            ORDER BY B.TAX_AMT DESC NULLS LAST, A.SORT_CD, A.CODE_CD;