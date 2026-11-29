DO $$
BEGIN

    BEGIN
        DROP TABLE IF EXISTS fact_pokupki CASCADE;
        DROP SEQUENCE IF EXISTS seq_fact_pokupki CASCADE;
    END;


    BEGIN
        CREATE SEQUENCE seq_fact_pokupki;
        COMMENT ON SEQUENCE seq_fact_pokupki IS 'Счётчик кодов таблицы фактов';

        CREATE TABLE fact_pokupki
        (
            id                  BIGINT NOT NULL DEFAULT NEXTVAL('seq_fact_pokupki'),
            product_id          BIGINT NOT NULL,
            measurement_unit_id BIGINT NOT NULL,
            product_group_id    BIGINT NOT NULL,
            vendor_id           BIGINT NOT NULL,
            quantity            NUMERIC(18,4) NOT NULL,
            amount              NUMERIC(18,2) NOT NULL,
            date_add            TIMESTAMP DEFAULT NOW(),
            time_id             BIGINT NOT NULL
        );
        ALTER SEQUENCE seq_fact_pokupki OWNED BY fact_pokupki.id;

        COMMENT ON TABLE  fact_pokupki                     IS 'Таблица фактов для учета закупки';
        COMMENT ON COLUMN fact_pokupki.id                  IS 'Код';
        COMMENT ON COLUMN fact_pokupki.product_id          IS 'Код номенклатуры';
        COMMENT ON COLUMN fact_pokupki.measurement_unit_id IS 'Код единицы измерения';
        COMMENT ON COLUMN fact_pokupki.product_group_id    IS 'Код группы номенклатуры';
        COMMENT ON COLUMN fact_pokupki.vendor_id           IS 'Код поставщика';
        COMMENT ON COLUMN fact_pokupki.quantity            IS 'Количество';
        COMMENT ON COLUMN fact_pokupki.amount              IS 'Сумма';
        COMMENT ON COLUMN fact_pokupki.date_add            IS 'Дата вставки';
        COMMENT ON COLUMN fact_pokupki.time_id             IS 'Код временного отрезка';


        EXCEPTION WHEN OTHERS THEN
            RAISE NOTICE 'Ошибка при создании таблицы: %', SQLERRM;
            RAISE;
    END;


    BEGIN
        ALTER TABLE fact_pokupki ADD CONSTRAINT pk_fact_pokupki PRIMARY KEY (id);
        COMMENT ON CONSTRAINT pk_fact_pokupki ON fact_pokupki IS 'Первичный ключ таблицы фактов закупки';

        ALTER TABLE fact_pokupki ADD CONSTRAINT fk_fact_pokupki_product
            FOREIGN KEY (product_id) REFERENCES dim_products (id);
        COMMENT ON CONSTRAINT fk_fact_pokupki_product ON fact_pokupki IS 'Связь с ресурсом номенклатуры';

        ALTER TABLE fact_pokupki ADD CONSTRAINT fk_fact_pokupki_measurement_unit
            FOREIGN KEY (measurement_unit_id) REFERENCES dim_measurement_units (id);
        COMMENT ON CONSTRAINT fk_fact_pokupki_measurement_unit ON fact_pokupki IS 'Связь с ресурсом единиц измерения';

        ALTER TABLE fact_pokupki ADD CONSTRAINT fk_fact_pokupki_product_group
            FOREIGN KEY (product_group_id) REFERENCES dim_product_groups (id);
        COMMENT ON CONSTRAINT fk_fact_pokupki_product_group ON fact_pokupki IS 'Связь с ресурсом групп номенклатуры';

        ALTER TABLE fact_pokupki ADD CONSTRAINT fk_fact_pokupki_vendor
            FOREIGN KEY (vendor_id) REFERENCES dim_vendors (id);
        COMMENT ON CONSTRAINT fk_fact_pokupki_vendor ON fact_pokupki IS 'Связь с ресурсом поставщиков';

        ALTER TABLE fact_pokupki ADD CONSTRAINT fk_fact_pokupki_time
            FOREIGN KEY (time_id) REFERENCES dim_time (id);
        COMMENT ON CONSTRAINT fk_fact_pokupki_time ON fact_pokupki IS 'Связь с ресурсом времени';

        EXCEPTION WHEN OTHERS THEN
            RAISE NOTICE 'Ошибка при создании ключей и связей: %', SQLERRM;
            RAISE;
    END;

END $$;