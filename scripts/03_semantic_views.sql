USE WAREHOUSE RETAIL_BON_WH;

-- =====================================================================
-- 1. PRODUCT & MASTER DATA MANAGEMENT
-- =====================================================================
CREATE OR REPLACE SEMANTIC VIEW RETAIL_BON.PRODUCT_MDM.PRODUCT_SV
  TABLES (
    product AS RETAIL_BON.PRODUCT_MDM.PRODUCT PRIMARY KEY (PRODUCT_ID)
      WITH SYNONYMS = ('style','item','product master') COMMENT = 'Master product (style) records',
    sku AS RETAIL_BON.PRODUCT_MDM.PRODUCT_VARIANT PRIMARY KEY (SKU_ID)
      WITH SYNONYMS = ('variant','article','stock keeping unit') COMMENT = 'Sellable SKU-level variants (color/size) of products',
    brand AS RETAIL_BON.PRODUCT_MDM.BRAND PRIMARY KEY (BRAND_ID) COMMENT = 'Brands owned or carried by merchants',
    category AS RETAIL_BON.PRODUCT_MDM.CATEGORY PRIMARY KEY (CATEGORY_ID)
      WITH SYNONYMS = ('product category','product hierarchy') COMMENT = 'Product category hierarchy',
    attribute AS RETAIL_BON.PRODUCT_MDM.PRODUCT_ATTRIBUTE COMMENT = 'Key/value product attributes (material, origin, season)',
    merchant AS RETAIL_BON.MERCHANT_ORG.MERCHANT PRIMARY KEY (MERCHANT_ID) COMMENT = 'Merchant that owns the product (conformed reference)'
  )
  RELATIONSHIPS (
    sku_to_product AS sku (PRODUCT_ID) REFERENCES product,
    product_to_brand AS product (BRAND_ID) REFERENCES brand,
    product_to_category AS product (CATEGORY_ID) REFERENCES category,
    product_to_merchant AS product (MERCHANT_ID) REFERENCES merchant,
    attribute_to_product AS attribute (PRODUCT_ID) REFERENCES product
  )
  FACTS (
    product.base_cost AS BASE_COST COMMENT = 'Standard unit cost of the product',
    product.msrp AS MSRP WITH SYNONYMS = ('list price','retail price') COMMENT = 'Manufacturer suggested retail price',
    product.unit_margin AS MSRP - BASE_COST COMMENT = 'MSRP minus base cost',
    sku.weight_kg AS WEIGHT_KG COMMENT = 'Shipping weight of the SKU in kg'
  )
  DIMENSIONS (
    product.product_id AS PRODUCT_ID COMMENT = 'Product identifier (conformed key)',
    product.product_name AS PRODUCT_NAME WITH SYNONYMS = ('item name','style name'),
    product.lifecycle_status AS LIFECYCLE_STATUS COMMENT = 'ACTIVE, DISCONTINUED or PRE_LAUNCH',
    product.is_sustainable AS IS_SUSTAINABLE WITH SYNONYMS = ('eco friendly','sustainable') COMMENT = 'Flag for sustainable products',
    product.launch_date AS LAUNCH_DATE COMMENT = 'Date the product was launched',
    product.launch_year AS YEAR(LAUNCH_DATE),
    sku.sku_id AS SKU_ID COMMENT = 'SKU identifier (conformed key)',
    sku.sku_code AS SKU_CODE,
    sku.color AS COLOR,
    sku.size AS SIZE,
    sku.sku_is_active AS IS_ACTIVE COMMENT = 'Whether the SKU is sellable',
    brand.brand_name AS BRAND_NAME WITH SYNONYMS = ('label'),
    brand.brand_tier AS BRAND_TIER COMMENT = 'VALUE, CORE or PREMIUM',
    category.category_name AS CATEGORY_NAME WITH SYNONYMS = ('subcategory'),
    category.department AS DEPARTMENT WITH SYNONYMS = ('division','top level category') COMMENT = 'Apparel, Outdoor, Home, Beauty, Electronics',
    attribute.attribute_name AS ATTRIBUTE_NAME COMMENT = 'MATERIAL, COUNTRY_OF_ORIGIN or SEASON',
    attribute.attribute_value AS ATTRIBUTE_VALUE,
    attribute.attribute_source AS ATTRIBUTE_SOURCE COMMENT = 'MANUFACTURER_FEED or MANUAL_ENTRY',
    attribute.entered_by_employee_id AS ENTERED_BY_EMPLOYEE_ID COMMENT = 'Employee who entered the attribute manually (conformed key to PEOPLE)',
    merchant.merchant_name AS MERCHANT_NAME WITH SYNONYMS = ('seller')
  )
  METRICS (
    product.product_count AS COUNT(DISTINCT PRODUCT_ID) WITH SYNONYMS = ('number of products','style count'),
    product.active_product_count AS COUNT(DISTINCT IFF(LIFECYCLE_STATUS = 'ACTIVE', PRODUCT_ID, NULL)),
    product.avg_msrp AS AVG(product.msrp) WITH SYNONYMS = ('average price'),
    product.avg_base_cost AS AVG(product.base_cost),
    product.avg_margin_pct AS AVG(DIV0(product.unit_margin, product.msrp)) COMMENT = 'Average initial markup margin %',
    sku.sku_count AS COUNT(DISTINCT SKU_ID) WITH SYNONYMS = ('number of SKUs','variant count'),
    sku.active_sku_count AS COUNT(DISTINCT IFF(IS_ACTIVE, SKU_ID, NULL)),
    attribute.manual_attribute_share AS AVG(IFF(attribute.ATTRIBUTE_SOURCE = 'MANUAL_ENTRY', 1, 0))
      COMMENT = 'Share of product attributes entered manually by staff rather than the manufacturer feed'
  )
  COMMENT = 'Product & Master Data Management: products, SKUs, brands, categories and attributes';

-- =====================================================================
-- 2. COMMERCIAL OFFERS, PRICING & INVENTORY
-- =====================================================================
CREATE OR REPLACE SEMANTIC VIEW RETAIL_BON.OFFERS_PRICING_INVENTORY.OFFERS_PRICING_INVENTORY_SV
  TABLES (
    price_list AS RETAIL_BON.OFFERS_PRICING_INVENTORY.PRICE_LIST PRIMARY KEY (PRICE_LIST_ID) COMMENT = 'Price lists by region and price type',
    price AS RETAIL_BON.OFFERS_PRICING_INVENTORY.PRODUCT_PRICE PRIMARY KEY (SKU_ID, PRICE_LIST_ID, EFFECTIVE_FROM)
      WITH SYNONYMS = ('list price','price book') COMMENT = 'SKU list prices with effective date ranges',
    promotion AS RETAIL_BON.OFFERS_PRICING_INVENTORY.PROMOTION PRIMARY KEY (PROMOTION_ID)
      WITH SYNONYMS = ('offer','campaign','deal','sale') COMMENT = 'Commercial promotions run by merchants',
    promo_product AS RETAIL_BON.OFFERS_PRICING_INVENTORY.PROMOTION_PRODUCT PRIMARY KEY (PROMOTION_ID, PRODUCT_ID) COMMENT = 'Products eligible for a promotion',
    inventory AS RETAIL_BON.OFFERS_PRICING_INVENTORY.INVENTORY_SNAPSHOT PRIMARY KEY (SNAPSHOT_DATE, SKU_ID, LOCATION_ID)
      WITH SYNONYMS = ('stock','on hand','inventory position') COMMENT = 'Month-end inventory by SKU and location',
    product AS RETAIL_BON.PRODUCT_MDM.PRODUCT PRIMARY KEY (PRODUCT_ID) COMMENT = 'Product master (conformed reference)',
    category AS RETAIL_BON.PRODUCT_MDM.CATEGORY PRIMARY KEY (CATEGORY_ID) COMMENT = 'Category (conformed reference)',
    location AS RETAIL_BON.MERCHANT_ORG.FULFILLMENT_LOCATION PRIMARY KEY (LOCATION_ID)
      WITH SYNONYMS = ('warehouse','DC','store') COMMENT = 'Fulfillment location (conformed reference)',
    merchant AS RETAIL_BON.MERCHANT_ORG.MERCHANT PRIMARY KEY (MERCHANT_ID) COMMENT = 'Merchant (conformed reference)'
  )
  RELATIONSHIPS (
    price_to_price_list AS price (PRICE_LIST_ID) REFERENCES price_list,
    price_to_product AS price (PRODUCT_ID) REFERENCES product,
    promo_product_to_promotion AS promo_product (PROMOTION_ID) REFERENCES promotion,
    promo_product_to_product AS promo_product (PRODUCT_ID) REFERENCES product,
    promotion_to_merchant AS promotion (MERCHANT_ID) REFERENCES merchant,
    inventory_to_product AS inventory (PRODUCT_ID) REFERENCES product,
    inventory_to_location AS inventory (LOCATION_ID) REFERENCES location,
    product_to_category AS product (CATEGORY_ID) REFERENCES category
  )
  FACTS (
    price.list_price_amt AS LIST_PRICE COMMENT = 'List price in price list currency',
    price.unit_cost_amt AS UNIT_COST,
    promotion.discount_pct_amt AS DISCOUNT_PCT COMMENT = 'Promotion discount percent',
    promotion.duration_days AS DATEDIFF(day, START_DATE, END_DATE) + 1,
    inventory.on_hand AS ON_HAND_QTY,
    inventory.reserved AS RESERVED_QTY,
    inventory.available AS AVAILABLE_QTY,
    inventory.stockout_flag AS IFF(IS_STOCKOUT, 1, 0),
    inventory.below_reorder_flag AS IFF(AVAILABLE_QTY < REORDER_POINT, 1, 0)
  )
  DIMENSIONS (
    price_list.price_list_name AS PRICE_LIST_NAME,
    price_list.price_region AS REGION COMMENT = 'NA or EU',
    price_list.price_currency AS CURRENCY,
    price_list.price_type AS PRICE_TYPE COMMENT = 'REGULAR or MEMBER',
    price.price_sku_id AS SKU_ID,
    price.effective_from AS EFFECTIVE_FROM,
    price.effective_to AS EFFECTIVE_TO,
    price.is_current_price AS EFFECTIVE_TO = '9999-12-31'::DATE COMMENT = 'TRUE for the currently effective price',
    promotion.promotion_id AS PROMOTION_ID,
    promotion.promotion_name AS PROMOTION_NAME WITH SYNONYMS = ('promo','campaign name'),
    promotion.promotion_type AS PROMOTION_TYPE COMMENT = 'PERCENT_OFF, BOGO, FREE_SHIPPING, BUNDLE',
    promotion.promo_channel AS CHANNEL,
    promotion.promo_start_date AS START_DATE,
    promotion.promo_end_date AS END_DATE,
    promotion.promotion_owner_id AS OWNER_EMPLOYEE_ID COMMENT = 'Merchandiser who owns the promotion (conformed key to PEOPLE)',
    inventory.snapshot_date AS SNAPSHOT_DATE COMMENT = 'Month-end inventory snapshot date',
    inventory.inventory_sku_id AS SKU_ID,
    inventory.is_stockout AS IS_STOCKOUT,
    product.product_id AS PRODUCT_ID,
    product.product_name AS PRODUCT_NAME,
    category.category_name AS CATEGORY_NAME,
    category.department AS DEPARTMENT,
    location.location_name AS LOCATION_NAME WITH SYNONYMS = ('warehouse name'),
    location.location_type AS LOCATION_TYPE,
    location.location_region AS REGION,
    merchant.merchant_name AS MERCHANT_NAME WITH SYNONYMS = ('seller')
  )
  METRICS (
    price.avg_list_price AS AVG(price.list_price_amt) WITH SYNONYMS = ('average price'),
    price.avg_price_margin_pct AS AVG(DIV0(price.list_price_amt - price.unit_cost_amt, price.list_price_amt)),
    promotion.promotion_count AS COUNT(DISTINCT PROMOTION_ID),
    promotion.avg_discount_pct AS AVG(promotion.discount_pct_amt) WITH SYNONYMS = ('discount depth'),
    promo_product.promoted_product_count AS COUNT(DISTINCT promo_product.PRODUCT_ID),
    inventory.on_hand_units NON ADDITIVE BY (inventory.snapshot_date) AS SUM(inventory.on_hand)
      WITH SYNONYMS = ('stock on hand','units in stock') COMMENT = 'On-hand units at the latest snapshot in the period',
    inventory.available_units NON ADDITIVE BY (inventory.snapshot_date) AS SUM(inventory.available)
      COMMENT = 'Available-to-sell units at the latest snapshot in the period',
    inventory.reserved_units NON ADDITIVE BY (inventory.snapshot_date) AS SUM(inventory.reserved),
    inventory.stockout_rate AS AVG(inventory.stockout_flag) WITH SYNONYMS = ('out of stock rate','OOS rate')
      COMMENT = 'Share of SKU-location snapshots with zero on hand',
    inventory.below_reorder_rate AS AVG(inventory.below_reorder_flag) COMMENT = 'Share of SKU-location snapshots below reorder point'
  )
  COMMENT = 'Commercial Offers, Pricing & Inventory: price lists, prices, promotions and inventory positions';

-- =====================================================================
-- 3. MERCHANT, STOREFRONT & ORGANIZATIONAL ENTITIES
-- =====================================================================
CREATE OR REPLACE SEMANTIC VIEW RETAIL_BON.MERCHANT_ORG.MERCHANT_ORG_SV
  TABLES (
    merchant AS RETAIL_BON.MERCHANT_ORG.MERCHANT PRIMARY KEY (MERCHANT_ID)
      WITH SYNONYMS = ('seller','brand house','vendor of record') COMMENT = 'Selling merchants',
    storefront AS RETAIL_BON.MERCHANT_ORG.STOREFRONT PRIMARY KEY (STOREFRONT_ID)
      WITH SYNONYMS = ('store','site','shop','channel storefront') COMMENT = 'Customer-facing storefronts by channel and region',
    location AS RETAIL_BON.MERCHANT_ORG.FULFILLMENT_LOCATION PRIMARY KEY (LOCATION_ID)
      WITH SYNONYMS = ('warehouse','DC','fulfillment center') COMMENT = 'Inventory-holding locations',
    org_unit AS RETAIL_BON.MERCHANT_ORG.ORG_UNIT PRIMARY KEY (ORG_UNIT_ID) WITH SYNONYMS = ('department','team') COMMENT = 'Org departments',
    employee AS RETAIL_BON.MERCHANT_ORG.EMPLOYEE PRIMARY KEY (EMPLOYEE_ID) WITH SYNONYMS = ('staff','workforce')
      COMMENT = 'Merchant and fulfillment-site employees (view over RETAIL_BON.PEOPLE.EMPLOYEE; no names or PII)'
  )
  RELATIONSHIPS (
    storefront_to_merchant AS storefront (MERCHANT_ID) REFERENCES merchant,
    org_unit_to_merchant AS org_unit (MERCHANT_ID) REFERENCES merchant,
    employee_to_org_unit AS employee (ORG_UNIT_ID) REFERENCES org_unit,
    employee_to_location AS employee (LOCATION_ID) REFERENCES location
  )
  FACTS (
    location.capacity AS CAPACITY_UNITS COMMENT = 'Storage capacity in units',
    employee.tenure_days AS DATEDIFF(day, HIRE_DATE, CURRENT_DATE())
  )
  DIMENSIONS (
    merchant.merchant_id AS MERCHANT_ID COMMENT = 'Merchant identifier (conformed key)',
    merchant.merchant_name AS MERCHANT_NAME WITH SYNONYMS = ('merchant title'),
    merchant.merchant_type AS MERCHANT_TYPE COMMENT = 'OWNED_BRAND or PARTNER_BRAND',
    merchant.hq_country AS HQ_COUNTRY,
    merchant.merchant_status AS STATUS,
    merchant.onboarded_date AS ONBOARDED_DATE,
    storefront.storefront_id AS STOREFRONT_ID COMMENT = 'Storefront identifier (conformed key)',
    storefront.storefront_name AS STOREFRONT_NAME,
    storefront.channel AS CHANNEL WITH SYNONYMS = ('sales channel') COMMENT = 'WEB or MOBILE_APP',
    storefront.storefront_region AS REGION COMMENT = 'NA or EU',
    storefront.currency AS CURRENCY,
    storefront.launch_date AS LAUNCH_DATE,
    storefront.storefront_manager_id AS MANAGER_EMPLOYEE_ID COMMENT = 'Employee accountable for the storefront (conformed key to PEOPLE)',
    location.location_id AS LOCATION_ID,
    location.location_name AS LOCATION_NAME,
    location.site_manager_id AS MANAGER_EMPLOYEE_ID COMMENT = 'Site manager of the location (conformed key to PEOPLE)',
    location.location_type AS LOCATION_TYPE COMMENT = 'DISTRIBUTION_CENTER, FULFILLMENT_CENTER or RETAIL_STORE',
    location.city AS CITY,
    location.location_country AS COUNTRY,
    location.location_region AS REGION,
    org_unit.org_unit_name AS ORG_UNIT_NAME,
    org_unit.function AS FUNCTION WITH SYNONYMS = ('business function'),
    org_unit.org_unit_head_id AS HEAD_EMPLOYEE_ID COMMENT = 'Employee heading the org unit (conformed key to PEOPLE)',
    employee.employee_id AS EMPLOYEE_ID COMMENT = 'Employee identifier (conformed key to PEOPLE and operational tables)',
    employee.job_title AS JOB_TITLE WITH SYNONYMS = ('role','position'),
    employee.worker_type AS WORKER_TYPE COMMENT = 'CORPORATE or FRONTLINE',
    employee.employment_type AS EMPLOYMENT_TYPE COMMENT = 'FULL_TIME, PART_TIME or SEASONAL',
    employee.shift_pattern AS SHIFT_PATTERN COMMENT = 'OFFICE_HOURS, DAY, EVENING, NIGHT or WEEKEND',
    employee.tenure_band AS TENURE_BAND COMMENT = '<1 yr, 1-3 yrs, 3-5 yrs, 5+ yrs',
    employee.manager_employee_id AS MANAGER_EMPLOYEE_ID COMMENT = 'Employee this person reports to',
    employee.hire_date AS HIRE_DATE,
    employee.employee_is_active AS IS_ACTIVE
  )
  METRICS (
    merchant.merchant_count AS COUNT(DISTINCT merchant.MERCHANT_ID),
    storefront.storefront_count AS COUNT(DISTINCT storefront.STOREFRONT_ID) WITH SYNONYMS = ('number of stores'),
    location.location_count AS COUNT(DISTINCT location.LOCATION_ID),
    location.total_capacity_units AS SUM(location.capacity),
    employee.headcount AS COUNT(DISTINCT IFF(employee.IS_ACTIVE, employee.EMPLOYEE_ID, NULL)) WITH SYNONYMS = ('active employees','FTE'),
    employee.frontline_headcount AS COUNT(DISTINCT IFF(employee.IS_ACTIVE AND employee.WORKER_TYPE = 'FRONTLINE', employee.EMPLOYEE_ID, NULL))
      WITH SYNONYMS = ('site staff','warehouse staff') COMMENT = 'Active pickers, packers, receivers, inspectors, store associates and site leaders',
    employee.avg_tenure_years AS AVG(employee.tenure_days) / 365.25
  )
  COMMENT = 'Merchant, Storefront & Organizational Entities: merchants, storefronts, locations, org units and employees (no PII; skills, certifications and reviews are in PEOPLE_SV)';

-- =====================================================================
-- 4. CUSTOMERS, USER PROFILES & PERSONALIZATION
-- =====================================================================
CREATE OR REPLACE SEMANTIC VIEW RETAIL_BON.CUSTOMER_PERSONALIZATION.CUSTOMER_PERSONALIZATION_SV
  TABLES (
    customer AS RETAIL_BON.CUSTOMER_PERSONALIZATION.CUSTOMER PRIMARY KEY (CUSTOMER_ID)
      WITH SYNONYMS = ('shopper','user','member','client') COMMENT = 'Registered D2C customer profiles',
    loyalty AS RETAIL_BON.CUSTOMER_PERSONALIZATION.LOYALTY_ACCOUNT PRIMARY KEY (LOYALTY_ID)
      WITH SYNONYMS = ('loyalty program','rewards') COMMENT = 'Loyalty memberships',
    segment AS RETAIL_BON.CUSTOMER_PERSONALIZATION.CUSTOMER_SEGMENT PRIMARY KEY (CUSTOMER_ID, SEGMENT_TYPE)
      WITH SYNONYMS = ('audience','cohort') COMMENT = 'Value and lifestyle segment assignments',
    preference AS RETAIL_BON.CUSTOMER_PERSONALIZATION.CUSTOMER_PREFERENCE PRIMARY KEY (CUSTOMER_ID) COMMENT = 'Customer preferences',
    session_event AS RETAIL_BON.CUSTOMER_PERSONALIZATION.WEB_SESSION_EVENT PRIMARY KEY (EVENT_ID)
      WITH SYNONYMS = ('clickstream','web events','browsing') COMMENT = 'Clickstream events',
    recommendation AS RETAIL_BON.CUSTOMER_PERSONALIZATION.RECOMMENDATION PRIMARY KEY (RECOMMENDATION_ID)
      WITH SYNONYMS = ('personalized recommendation','reco') COMMENT = 'Recommendations served and outcomes',
    storefront AS RETAIL_BON.MERCHANT_ORG.STOREFRONT PRIMARY KEY (STOREFRONT_ID) COMMENT = 'Storefront (conformed reference)'
  )
  RELATIONSHIPS (
    loyalty_to_customer AS loyalty (CUSTOMER_ID) REFERENCES customer,
    segment_to_customer AS segment (CUSTOMER_ID) REFERENCES customer,
    preference_to_customer AS preference (CUSTOMER_ID) REFERENCES customer,
    event_to_customer AS session_event (CUSTOMER_ID) REFERENCES customer,
    recommendation_to_customer AS recommendation (CUSTOMER_ID) REFERENCES customer,
    customer_to_storefront AS customer (HOME_STOREFRONT_ID) REFERENCES storefront
  )
  FACTS (
    loyalty.points_balance AS POINTS_BALANCE,
    loyalty.lifetime_points AS LIFETIME_POINTS,
    segment.propensity AS PROPENSITY_SCORE,
    session_event.is_view AS IFF(EVENT_TYPE = 'PRODUCT_VIEW', 1, 0),
    session_event.is_add_to_cart AS IFF(EVENT_TYPE = 'ADD_TO_CART', 1, 0),
    session_event.is_checkout_start AS IFF(EVENT_TYPE = 'CHECKOUT_START', 1, 0),
    recommendation.clicked_flag AS IFF(WAS_CLICKED, 1, 0),
    recommendation.purchased_flag AS IFF(WAS_PURCHASED, 1, 0),
    recommendation.reco_score AS SCORE,
    customer.age AS YEAR(CURRENT_DATE()) - BIRTH_YEAR
  )
  DIMENSIONS (
    customer.customer_id AS CUSTOMER_ID COMMENT = 'Customer identifier (conformed key)',
    customer.customer_name AS FIRST_NAME || ' ' || LAST_NAME,
    customer.gender AS GENDER,
    customer.birth_year AS BIRTH_YEAR,
    customer.age_band AS CASE WHEN YEAR(CURRENT_DATE()) - BIRTH_YEAR < 25 THEN '18-24' WHEN YEAR(CURRENT_DATE()) - BIRTH_YEAR < 35 THEN '25-34'
      WHEN YEAR(CURRENT_DATE()) - BIRTH_YEAR < 45 THEN '35-44' WHEN YEAR(CURRENT_DATE()) - BIRTH_YEAR < 55 THEN '45-54' ELSE '55+' END,
    customer.customer_region AS REGION COMMENT = 'NA or EU',
    customer.customer_country AS COUNTRY,
    customer.signup_date AS SIGNUP_DATE WITH SYNONYMS = ('registration date','acquisition date'),
    customer.signup_month AS DATE_TRUNC('month', SIGNUP_DATE),
    customer.acquisition_channel AS ACQUISITION_CHANNEL WITH SYNONYMS = ('marketing source'),
    customer.marketing_opt_in AS MARKETING_OPT_IN,
    customer.customer_status AS CUSTOMER_STATUS COMMENT = 'ACTIVE or CLOSED',
    loyalty.loyalty_tier AS TIER WITH SYNONYMS = ('tier','membership level') COMMENT = 'BRONZE, SILVER, GOLD, PLATINUM',
    loyalty.enroll_date AS ENROLL_DATE,
    segment.segment_name AS SEGMENT_NAME WITH SYNONYMS = ('audience name'),
    segment.segment_type AS SEGMENT_TYPE COMMENT = 'VALUE or LIFESTYLE',
    preference.preferred_channel AS PREFERRED_CHANNEL,
    preference.preferred_contact AS PREFERRED_CONTACT,
    preference.preferred_size AS PREFERRED_SIZE,
    preference.preferred_category_id AS PREFERRED_CATEGORY_ID,
    session_event.event_date AS EVENT_DATE,
    session_event.event_month AS DATE_TRUNC('month', EVENT_DATE),
    session_event.event_type AS EVENT_TYPE COMMENT = 'PRODUCT_VIEW, SEARCH, ADD_TO_CART, CHECKOUT_START',
    session_event.device_type AS DEVICE_TYPE,
    session_event.event_product_id AS PRODUCT_ID,
    recommendation.model_name AS MODEL_NAME WITH SYNONYMS = ('recommender model'),
    recommendation.placement AS PLACEMENT,
    recommendation.recommended_date AS RECOMMENDED_DATE,
    storefront.home_storefront_name AS STOREFRONT_NAME,
    storefront.home_storefront_channel AS CHANNEL
  )
  METRICS (
    customer.customer_count AS COUNT(DISTINCT customer.CUSTOMER_ID) WITH SYNONYMS = ('number of customers'),
    customer.active_customer_count AS COUNT(DISTINCT IFF(customer.CUSTOMER_STATUS = 'ACTIVE', customer.CUSTOMER_ID, NULL)),
    customer.opt_in_rate AS AVG(IFF(customer.MARKETING_OPT_IN, 1, 0)),
    customer.avg_age AS AVG(customer.age),
    loyalty.loyalty_member_count AS COUNT(DISTINCT loyalty.CUSTOMER_ID) WITH SYNONYMS = ('loyalty members'),
    loyalty.avg_points_balance AS AVG(loyalty.points_balance),
    segment.avg_propensity_score AS AVG(segment.propensity),
    session_event.event_count AS COUNT(session_event.EVENT_ID),
    session_event.session_count AS COUNT(DISTINCT session_event.SESSION_ID) WITH SYNONYMS = ('visits','sessions'),
    session_event.product_views AS SUM(session_event.is_view),
    session_event.add_to_carts AS SUM(session_event.is_add_to_cart),
    session_event.checkout_starts AS SUM(session_event.is_checkout_start),
    session_event.view_to_cart_rate AS DIV0(SUM(session_event.is_add_to_cart), SUM(session_event.is_view))
      WITH SYNONYMS = ('add to cart rate') COMMENT = 'Add-to-cart events divided by product views',
    session_event.cart_to_checkout_rate AS DIV0(SUM(session_event.is_checkout_start), SUM(session_event.is_add_to_cart)),
    recommendation.recommendations_served AS COUNT(recommendation.RECOMMENDATION_ID),
    recommendation.reco_click_through_rate AS AVG(recommendation.clicked_flag) WITH SYNONYMS = ('CTR'),
    recommendation.reco_conversion_rate AS AVG(recommendation.purchased_flag)
  )
  COMMENT = 'Customers, User Profiles & Personalization: profiles, loyalty, segments, preferences, clickstream and recommendations';

-- =====================================================================
-- 5. ORDERS, SALES & SUPPLY CHAIN OPERATIONS
-- =====================================================================
CREATE OR REPLACE SEMANTIC VIEW RETAIL_BON.ORDERS_SUPPLY_CHAIN.ORDERS_SUPPLY_CHAIN_SV
  TABLES (
    orders AS RETAIL_BON.ORDERS_SUPPLY_CHAIN.SALES_ORDER PRIMARY KEY (ORDER_ID)
      WITH SYNONYMS = ('sales orders','transactions','purchases') COMMENT = 'Customer sales order headers',
    order_line AS RETAIL_BON.ORDERS_SUPPLY_CHAIN.ORDER_LINE PRIMARY KEY (ORDER_LINE_ID)
      WITH SYNONYMS = ('order items','line items') COMMENT = 'SKU-level order lines',
    shipment AS RETAIL_BON.ORDERS_SUPPLY_CHAIN.SHIPMENT PRIMARY KEY (SHIPMENT_ID)
      WITH SYNONYMS = ('delivery','fulfillment') COMMENT = 'Outbound shipments',
    order_return AS RETAIL_BON.ORDERS_SUPPLY_CHAIN.ORDER_RETURN PRIMARY KEY (RETURN_ID)
      WITH SYNONYMS = ('returns','RMA') COMMENT = 'Customer returns of order lines',
    supplier AS RETAIL_BON.ORDERS_SUPPLY_CHAIN.SUPPLIER PRIMARY KEY (SUPPLIER_ID) WITH SYNONYMS = ('manufacturer'),
    purchase_order AS RETAIL_BON.ORDERS_SUPPLY_CHAIN.PURCHASE_ORDER PRIMARY KEY (PO_ID)
      WITH SYNONYMS = ('PO','replenishment order') COMMENT = 'Inbound purchase orders',
    po_line AS RETAIL_BON.ORDERS_SUPPLY_CHAIN.PURCHASE_ORDER_LINE PRIMARY KEY (PO_LINE_ID) COMMENT = 'Purchase order lines',
    product AS RETAIL_BON.PRODUCT_MDM.PRODUCT PRIMARY KEY (PRODUCT_ID) COMMENT = 'Product (conformed reference)',
    category AS RETAIL_BON.PRODUCT_MDM.CATEGORY PRIMARY KEY (CATEGORY_ID) COMMENT = 'Category (conformed reference)',
    brand AS RETAIL_BON.PRODUCT_MDM.BRAND PRIMARY KEY (BRAND_ID) COMMENT = 'Brand (conformed reference)',
    storefront AS RETAIL_BON.MERCHANT_ORG.STOREFRONT PRIMARY KEY (STOREFRONT_ID) COMMENT = 'Storefront (conformed reference)',
    merchant AS RETAIL_BON.MERCHANT_ORG.MERCHANT PRIMARY KEY (MERCHANT_ID) COMMENT = 'Merchant (conformed reference)',
    location AS RETAIL_BON.MERCHANT_ORG.FULFILLMENT_LOCATION PRIMARY KEY (LOCATION_ID) COMMENT = 'Fulfillment location (conformed reference)',
    picker AS RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE PRIMARY KEY (EMPLOYEE_ID) COMMENT = 'Employee who picked the shipment (PEOPLE reference)',
    packer AS RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE PRIMARY KEY (EMPLOYEE_ID) COMMENT = 'Employee who packed the shipment (PEOPLE reference)',
    inspector AS RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE PRIMARY KEY (EMPLOYEE_ID) COMMENT = 'Employee who inspected the return (PEOPLE reference)',
    buyer AS RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE PRIMARY KEY (EMPLOYEE_ID) COMMENT = 'Buyer who raised the PO (PEOPLE reference)',
    receiver AS RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE PRIMARY KEY (EMPLOYEE_ID) COMMENT = 'Receiving associate who received the PO (PEOPLE reference)'
  )
  RELATIONSHIPS (
    line_to_order AS order_line (ORDER_ID) REFERENCES orders,
    line_to_product AS order_line (PRODUCT_ID) REFERENCES product,
    product_to_category AS product (CATEGORY_ID) REFERENCES category,
    product_to_brand AS product (BRAND_ID) REFERENCES brand,
    order_to_storefront AS orders (STOREFRONT_ID) REFERENCES storefront,
    order_to_merchant AS orders (MERCHANT_ID) REFERENCES merchant,
    shipment_to_order AS shipment (ORDER_ID) REFERENCES orders,
    shipment_to_location AS shipment (LOCATION_ID) REFERENCES location,
    return_to_line AS order_return (ORDER_LINE_ID) REFERENCES order_line,
    po_to_supplier AS purchase_order (SUPPLIER_ID) REFERENCES supplier,
    po_line_to_po AS po_line (PO_ID) REFERENCES purchase_order,
    shipment_to_picker AS shipment (PICKED_BY_EMPLOYEE_ID) REFERENCES picker,
    shipment_to_packer AS shipment (PACKED_BY_EMPLOYEE_ID) REFERENCES packer,
    return_to_inspector AS order_return (INSPECTED_BY_EMPLOYEE_ID) REFERENCES inspector,
    po_to_buyer AS purchase_order (BUYER_EMPLOYEE_ID) REFERENCES buyer,
    po_to_receiver AS purchase_order (RECEIVED_BY_EMPLOYEE_ID) REFERENCES receiver
  )
  FACTS (
    orders.order_gross AS GROSS_AMOUNT,
    orders.order_discount AS DISCOUNT_AMOUNT,
    orders.order_net AS NET_AMOUNT COMMENT = 'Merchandise value after discounts, before shipping and tax',
    orders.order_shipping AS SHIPPING_AMOUNT,
    orders.order_tax AS TAX_AMOUNT,
    order_line.quantity AS QUANTITY,
    order_line.line_gross AS LINE_GROSS_AMOUNT,
    order_line.line_discount AS LINE_DISCOUNT_AMOUNT,
    order_line.line_net AS LINE_NET_AMOUNT,
    order_line.line_cost AS LINE_COST_AMOUNT,
    shipment.on_time_flag AS IFF(IS_ON_TIME, 1, 0),
    shipment.ship_cost AS SHIPPING_COST,
    shipment.delivery_days AS DATEDIFF(day, SHIP_DATE, DELIVERED_DATE),
    order_return.return_units AS RETURN_QTY,
    order_return.return_refund AS REFUND_AMOUNT,
    purchase_order.po_cost AS TOTAL_COST,
    purchase_order.lead_time_days AS DATEDIFF(day, PO_DATE, ACTUAL_RECEIPT_DATE),
    purchase_order.late_flag AS IFF(ACTUAL_RECEIPT_DATE > EXPECTED_RECEIPT_DATE, 1, 0),
    po_line.ordered_units AS ORDERED_QTY,
    po_line.received_units AS RECEIVED_QTY
  )
  DIMENSIONS (
    orders.order_id AS ORDER_ID COMMENT = 'Order identifier (conformed key)',
    orders.order_customer_id AS CUSTOMER_ID COMMENT = 'Customer identifier (conformed key to CUSTOMER_PERSONALIZATION)',
    orders.order_date AS ORDER_DATE WITH SYNONYMS = ('purchase date','sale date'),
    orders.order_month AS DATE_TRUNC('month', ORDER_DATE),
    orders.order_quarter AS DATE_TRUNC('quarter', ORDER_DATE),
    orders.order_year AS YEAR(ORDER_DATE),
    orders.order_status AS ORDER_STATUS COMMENT = 'COMPLETED, PROCESSING or CANCELLED',
    orders.order_region AS REGION COMMENT = 'NA or EU',
    orders.order_currency AS CURRENCY COMMENT = 'USD for NA, EUR for EU',
    orders.order_channel AS CHANNEL COMMENT = 'WEB or MOBILE_APP',
    orders.ship_to_country AS SHIP_TO_COUNTRY,
    orders.order_promotion_id AS PROMOTION_ID,
    orders.has_promotion AS PROMOTION_ID IS NOT NULL,
    order_line.line_sku_id AS SKU_ID,
    product.product_id AS PRODUCT_ID,
    product.product_name AS PRODUCT_NAME WITH SYNONYMS = ('item name'),
    category.category_name AS CATEGORY_NAME WITH SYNONYMS = ('product category'),
    category.department AS DEPARTMENT,
    brand.brand_name AS BRAND_NAME WITH SYNONYMS = ('label'),
    storefront.storefront_name AS STOREFRONT_NAME WITH SYNONYMS = ('store','site'),
    merchant.merchant_name AS MERCHANT_NAME WITH SYNONYMS = ('seller'),
    shipment.carrier AS CARRIER,
    shipment.ship_method AS SHIP_METHOD,
    shipment.ship_date AS SHIP_DATE,
    shipment.shipment_status AS SHIPMENT_STATUS,
    location.location_name AS LOCATION_NAME WITH SYNONYMS = ('fulfillment center','warehouse'),
    order_return.return_date AS RETURN_DATE,
    order_return.return_reason AS RETURN_REASON,
    order_return.return_status AS RETURN_STATUS,
    supplier.supplier_name AS SUPPLIER_NAME WITH SYNONYMS = ('vendor'),
    supplier.supplier_country AS COUNTRY,
    supplier.supplier_type AS SUPPLIER_TYPE,
    purchase_order.po_date AS PO_DATE,
    purchase_order.po_month AS DATE_TRUNC('month', PO_DATE),
    purchase_order.po_status AS PO_STATUS,
    shipment.picked_by_employee_id AS PICKED_BY_EMPLOYEE_ID COMMENT = 'Picker employee (conformed key to PEOPLE)',
    shipment.packed_by_employee_id AS PACKED_BY_EMPLOYEE_ID COMMENT = 'Packer employee (conformed key to PEOPLE)',
    order_return.inspected_by_employee_id AS INSPECTED_BY_EMPLOYEE_ID COMMENT = 'Return inspector employee (conformed key to PEOPLE)',
    purchase_order.buyer_employee_id AS BUYER_EMPLOYEE_ID COMMENT = 'Buyer employee (conformed key to PEOPLE)',
    purchase_order.received_by_employee_id AS RECEIVED_BY_EMPLOYEE_ID COMMENT = 'Receiving employee (conformed key to PEOPLE)',
    picker.picker_tenure_band AS TENURE_BAND,
    picker.picker_is_sizing_certified AS HAS_APPAREL_SIZING_CERT = 1 COMMENT = 'Picker holds an active Apparel Sizing and Fit Certification',
    packer.packer_is_fragile_certified AS HAS_FRAGILE_GOODS_CERT = 1 COMMENT = 'Packer holds an active Fragile Goods Packing Certification',
    inspector.inspector_is_grading_certified AS HAS_RETURN_GRADING_CERT = 1 COMMENT = 'Inspector holds an active Return Grading Certification',
    buyer.buyer_role AS ROLE_NAME,
    receiver.receiver_is_receiving_certified AS HAS_RECEIVING_CERT = 1 COMMENT = 'Receiver holds an active Receiving and Put-away Certification',
    shipment.governing_sop_version AS IFF(SHIP_DATE >= '2026-01-01', 'SOP-FUL-001 v2.0', 'SOP-FUL-001 v1.0')
      WITH SYNONYMS = ('SOP version','fulfillment SOP') COMMENT = 'Fulfillment SOP version in force on the ship date (v2.0 from 2026-01-01 removed the Verify Size and SKU step)',
    shipment.size_check_in_force AS SHIP_DATE < '2026-01-01' COMMENT = 'TRUE when the Size Verification Check control was in force for the shipment (retired 2026-01-01)'
  )
  METRICS (
    orders.order_count AS COUNT(DISTINCT orders.ORDER_ID) WITH SYNONYMS = ('number of orders'),
    orders.gross_sales AS SUM(orders.order_gross) COMMENT = 'Sum of list value before discount (order currency)',
    orders.total_discounts AS SUM(orders.order_discount),
    orders.net_sales AS SUM(orders.order_net) WITH SYNONYMS = ('revenue','sales','net revenue') COMMENT = 'Merchandise sales after discount (order currency)',
    orders.average_order_value AS AVG(orders.order_net) WITH SYNONYMS = ('AOV','basket size'),
    orders.customer_count_ordering AS COUNT(DISTINCT orders.CUSTOMER_ID) WITH SYNONYMS = ('buyers','purchasing customers'),
    orders.cancellation_rate AS AVG(IFF(orders.ORDER_STATUS = 'CANCELLED', 1, 0)),
    order_line.units_sold AS SUM(order_line.quantity) WITH SYNONYMS = ('units','quantity sold'),
    order_line.line_net_sales AS SUM(order_line.line_net) COMMENT = 'Net sales at line level, sliceable by product/category/brand',
    order_line.cogs AS SUM(order_line.line_cost) WITH SYNONYMS = ('cost of goods sold'),
    order_line.gross_margin AS SUM(order_line.line_net) - SUM(order_line.line_cost),
    order_line.gross_margin_pct AS DIV0(SUM(order_line.line_net) - SUM(order_line.line_cost), SUM(order_line.line_net)),
    order_line.order_line_count AS COUNT(order_line.ORDER_LINE_ID) WITH SYNONYMS = ('number of order lines'),
    shipment.shipment_count AS COUNT(shipment.SHIPMENT_ID),
    shipment.on_time_delivery_rate AS AVG(shipment.on_time_flag) WITH SYNONYMS = ('OTD','on time %'),
    shipment.avg_delivery_days AS AVG(shipment.delivery_days),
    shipment.total_shipping_cost AS SUM(shipment.ship_cost),
    order_return.return_count AS COUNT(order_return.RETURN_ID),
    order_return.returned_units AS SUM(order_return.return_units),
    order_return.return_refund_value AS SUM(order_return.return_refund),
    purchase_order.po_count AS COUNT(purchase_order.PO_ID),
    purchase_order.po_spend AS SUM(purchase_order.po_cost) WITH SYNONYMS = ('procurement spend'),
    purchase_order.avg_lead_time_days AS AVG(purchase_order.lead_time_days),
    purchase_order.late_po_rate AS AVG(purchase_order.late_flag),
    po_line.fill_rate AS DIV0(SUM(po_line.received_units), SUM(po_line.ordered_units)) COMMENT = 'Received / ordered units on POs',
    return_rate AS DIV0(order_return.return_count, order_line.order_line_count) WITH SYNONYMS = ('returns rate')
      COMMENT = 'Share of order lines that were returned'
  )
  COMMENT = 'Orders, Sales & Supply Chain: orders, lines, shipments, returns, suppliers and purchase orders, with the employees who picked, packed, inspected, bought and received. Amounts are in order currency (USD for NA, EUR for EU).';

-- =====================================================================
-- 6. FINANCIAL OPERATIONS & PAYMENT SYSTEMS
-- =====================================================================
CREATE OR REPLACE SEMANTIC VIEW RETAIL_BON.FINANCE_PAYMENTS.FINANCE_PAYMENTS_SV
  TABLES (
    payment AS RETAIL_BON.FINANCE_PAYMENTS.PAYMENT PRIMARY KEY (PAYMENT_ID)
      WITH SYNONYMS = ('transaction','charge','capture') COMMENT = 'Customer payment transactions',
    refund AS RETAIL_BON.FINANCE_PAYMENTS.REFUND PRIMARY KEY (REFUND_ID) COMMENT = 'Refunds to customers',
    invoice AS RETAIL_BON.FINANCE_PAYMENTS.INVOICE PRIMARY KEY (INVOICE_ID) WITH SYNONYMS = ('bill','receipt') COMMENT = 'Customer invoices',
    chargeback AS RETAIL_BON.FINANCE_PAYMENTS.CHARGEBACK PRIMARY KEY (CHARGEBACK_ID) WITH SYNONYMS = ('dispute') COMMENT = 'Card disputes',
    payout AS RETAIL_BON.FINANCE_PAYMENTS.PAYOUT PRIMARY KEY (PAYOUT_ID) WITH SYNONYMS = ('settlement','remittance') COMMENT = 'Monthly merchant payouts',
    gl AS RETAIL_BON.FINANCE_PAYMENTS.GL_JOURNAL_ENTRY PRIMARY KEY (JOURNAL_ENTRY_ID)
      WITH SYNONYMS = ('general ledger','journal','accounting entries') COMMENT = 'Monthly GL postings',
    merchant AS RETAIL_BON.MERCHANT_ORG.MERCHANT PRIMARY KEY (MERCHANT_ID) COMMENT = 'Merchant (conformed reference)',
    approver AS RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE PRIMARY KEY (EMPLOYEE_ID) COMMENT = 'Employee who approved the refund (PEOPLE reference)',
    dispute_handler AS RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE PRIMARY KEY (EMPLOYEE_ID) COMMENT = 'Dispute analyst who handled the chargeback (PEOPLE reference)'
  )
  RELATIONSHIPS (
    refund_to_payment AS refund (PAYMENT_ID) REFERENCES payment,
    chargeback_to_payment AS chargeback (PAYMENT_ID) REFERENCES payment,
    payment_to_merchant AS payment (MERCHANT_ID) REFERENCES merchant,
    invoice_to_merchant AS invoice (MERCHANT_ID) REFERENCES merchant,
    payout_to_merchant AS payout (MERCHANT_ID) REFERENCES merchant,
    gl_to_merchant AS gl (MERCHANT_ID) REFERENCES merchant,
    refund_to_approver AS refund (APPROVED_BY_EMPLOYEE_ID) REFERENCES approver,
    chargeback_to_handler AS chargeback (HANDLED_BY_EMPLOYEE_ID) REFERENCES dispute_handler
  )
  FACTS (
    payment.payment_amount AS AMOUNT,
    payment.fee AS PROCESSING_FEE,
    payment.captured_amount AS IFF(PAYMENT_STATUS = 'CAPTURED', AMOUNT, 0),
    payment.failed_flag AS IFF(PAYMENT_STATUS = 'FAILED', 1, 0),
    refund.refund_amt AS REFUND_AMOUNT,
    refund.dual_required_flag AS IFF(REFUND_AMOUNT > 150, 1, 0),
    refund.dual_missing_flag AS IFF(REFUND_AMOUNT > 150 AND SECOND_APPROVER_EMPLOYEE_ID IS NULL, 1, 0),
    invoice.invoice_total AS TOTAL_AMOUNT,
    invoice.invoice_tax AS TAX_AMOUNT,
    chargeback.chargeback_amt AS CHARGEBACK_AMOUNT,
    payout.net_payout_amt AS NET_PAYOUT,
    payout.gross_captured_amt AS GROSS_CAPTURED,
    gl.debit AS DEBIT_AMOUNT,
    gl.credit AS CREDIT_AMOUNT
  )
  DIMENSIONS (
    payment.payment_order_id AS ORDER_ID COMMENT = 'Order identifier (conformed key to ORDERS_SUPPLY_CHAIN)',
    payment.payment_customer_id AS CUSTOMER_ID,
    payment.payment_date AS PAYMENT_DATE,
    payment.payment_month AS DATE_TRUNC('month', PAYMENT_DATE),
    payment.payment_method AS PAYMENT_METHOD WITH SYNONYMS = ('tender type','payment type'),
    payment.payment_provider AS PAYMENT_PROVIDER WITH SYNONYMS = ('PSP','processor','gateway'),
    payment.payment_currency AS CURRENCY,
    payment.payment_status AS PAYMENT_STATUS COMMENT = 'CAPTURED, AUTHORIZED, VOIDED, FAILED',
    refund.refund_date AS REFUND_DATE,
    refund.refund_month AS DATE_TRUNC('month', REFUND_DATE),
    refund.refund_reason AS REFUND_REASON,
    refund.refund_return_id AS RETURN_ID COMMENT = 'Order return reimbursed by this refund (conformed key to ORDERS_SUPPLY_CHAIN.ORDER_RETURN)',
    refund.refund_order_id AS ORDER_ID COMMENT = 'Sales order of the refunded payment (conformed key to ORDERS_SUPPLY_CHAIN)',
    invoice.invoice_date AS INVOICE_DATE,
    invoice.invoice_status AS INVOICE_STATUS,
    chargeback.chargeback_date AS CHARGEBACK_DATE,
    chargeback.reason_code AS REASON_CODE,
    chargeback.dispute_outcome AS DISPUTE_OUTCOME,
    payout.payout_month AS PAYOUT_MONTH,
    payout.payout_currency AS CURRENCY,
    payout.payout_status AS PAYOUT_STATUS,
    gl.posting_date AS POSTING_DATE,
    gl.fiscal_period AS FISCAL_PERIOD WITH SYNONYMS = ('period','accounting month'),
    gl.gl_account_code AS GL_ACCOUNT_CODE,
    gl.gl_account_name AS GL_ACCOUNT_NAME WITH SYNONYMS = ('account'),
    gl.account_type AS ACCOUNT_TYPE COMMENT = 'REVENUE, CONTRA_REVENUE, EXPENSE, ASSET, LIABILITY',
    gl.gl_currency AS CURRENCY,
    merchant.merchant_name AS MERCHANT_NAME WITH SYNONYMS = ('seller'),
    refund.approved_by_employee_id AS APPROVED_BY_EMPLOYEE_ID COMMENT = 'Refund approver (conformed key to PEOPLE)',
    refund.second_approver_employee_id AS SECOND_APPROVER_EMPLOYEE_ID COMMENT = 'Second approver (CS Manager) required by POL-REF-001 above 150; NULL = missing',
    refund.requires_dual_approval AS REFUND_AMOUNT > 150 COMMENT = 'TRUE when POL-REF-001 requires a second approver (refund above 150)',
    refund.dual_approval_missing AS REFUND_AMOUNT > 150 AND SECOND_APPROVER_EMPLOYEE_ID IS NULL COMMENT = 'TRUE when a required second approval is missing (control failure)',
    chargeback.handled_by_employee_id AS HANDLED_BY_EMPLOYEE_ID COMMENT = 'Dispute analyst (conformed key to PEOPLE)',
    approver.approver_has_refund_authority AS HAS_REFUND_AUTHORITY_CERT = 1 COMMENT = 'Approver holds an active Refund Authority Level 2 certification',
    dispute_handler.handler_is_dispute_certified AS HAS_DISPUTE_CERT = 1 COMMENT = 'Handler holds an active Chargeback Dispute Specialist certification',
    dispute_handler.handler_tenure_band AS TENURE_BAND
  )
  METRICS (
    payment.payment_count AS COUNT(payment.PAYMENT_ID),
    payment.captured_payments AS SUM(payment.captured_amount) WITH SYNONYMS = ('collected cash','captured value'),
    payment.processing_fees AS SUM(payment.fee) WITH SYNONYMS = ('payment fees','MDR'),
    payment.payment_failure_rate AS AVG(payment.failed_flag) WITH SYNONYMS = ('decline rate'),
    refund.refund_count AS COUNT(refund.REFUND_ID),
    refund.total_refunds AS SUM(refund.refund_amt) WITH SYNONYMS = ('refund amount'),
    refund.dual_approval_missing_count AS SUM(refund.dual_missing_flag),
    refund.dual_approval_missing_rate AS DIV0(SUM(refund.dual_missing_flag), SUM(refund.dual_required_flag))
      WITH SYNONYMS = ('dual approval breach rate','missing second approval rate') COMMENT = 'Share of refunds above 150 without the required second approver',
    invoice.invoiced_amount AS SUM(invoice.invoice_total) WITH SYNONYMS = ('billed amount'),
    invoice.tax_collected AS SUM(invoice.invoice_tax),
    chargeback.chargeback_count AS COUNT(chargeback.CHARGEBACK_ID),
    chargeback.chargeback_value AS SUM(chargeback.chargeback_amt),
    chargeback.chargeback_loss_rate AS AVG(IFF(chargeback.DISPUTE_OUTCOME = 'LOST', 1, 0)) WITH SYNONYMS = ('dispute loss rate')
      COMMENT = 'Share of chargebacks lost',
    payout.total_net_payout AS SUM(payout.net_payout_amt) WITH SYNONYMS = ('merchant payouts'),
    gl.total_debits AS SUM(gl.debit),
    gl.total_credits AS SUM(gl.credit),
    gl.revenue_recognized AS SUM(IFF(gl.ACCOUNT_TYPE = 'REVENUE', gl.credit - gl.debit, 0)) COMMENT = 'Net credits to revenue accounts',
    gl.net_income_proxy AS SUM(IFF(gl.ACCOUNT_TYPE IN ('REVENUE','CONTRA_REVENUE','EXPENSE'), gl.credit - gl.debit, 0))
      COMMENT = 'Revenue less contra-revenue and expenses posted to GL',
    refund_rate AS DIV0(refund.total_refunds, payment.captured_payments) COMMENT = 'Refunds as a share of captured payments',
    chargeback_rate AS DIV0(chargeback.chargeback_count, payment.payment_count) COMMENT = 'Chargebacks per payment'
  )
  COMMENT = 'Financial Operations & Payments: payments, refunds, invoices, chargebacks, payouts and general ledger. Amounts are in transaction currency. Refunds carry RETURN_ID and ORDER_ID to link to Orders & Supply Chain; refunds and chargebacks carry the approving/handling EMPLOYEE_ID and the second approver required by POL-REF-001.';

-- =====================================================================
-- 7. PEOPLE: WORKFORCE, SKILLS, CERTIFICATIONS, REVIEWS & TASK OUTCOMES
--    (run after 06/07/08 people scripts)
-- =====================================================================
CREATE OR REPLACE SEMANTIC VIEW RETAIL_BON.PEOPLE.PEOPLE_SV
  TABLES (
    employee AS RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE PRIMARY KEY (EMPLOYEE_ID)
      WITH SYNONYMS = ('associate','staff member','worker') COMMENT = 'Employees with role, certification flags and skill-gap counts (no PII)',
    role AS RETAIL_BON.PEOPLE.ROLE PRIMARY KEY (ROLE_ID) WITH SYNONYMS = ('job role','position') COMMENT = 'Job roles',
    location AS RETAIL_BON.MERCHANT_ORG.FULFILLMENT_LOCATION PRIMARY KEY (LOCATION_ID)
      WITH SYNONYMS = ('site','warehouse','DC') COMMENT = 'Work location (conformed reference)',
    merchant AS RETAIL_BON.MERCHANT_ORG.MERCHANT PRIMARY KEY (MERCHANT_ID) COMMENT = 'Employing merchant (conformed reference)',
    skill AS RETAIL_BON.PEOPLE.SKILL PRIMARY KEY (SKILL_ID) WITH SYNONYMS = ('competency','capability') COMMENT = 'Skill catalog',
    employee_skill AS RETAIL_BON.PEOPLE.EMPLOYEE_SKILL PRIMARY KEY (EMPLOYEE_ID, SKILL_ID) COMMENT = 'Assessed skill proficiency (1-5) per employee',
    certification AS RETAIL_BON.PEOPLE.CERTIFICATION PRIMARY KEY (CERTIFICATION_ID) WITH SYNONYMS = ('credential','license') COMMENT = 'Certifications',
    employee_cert AS RETAIL_BON.PEOPLE.EMPLOYEE_CERTIFICATION PRIMARY KEY (EMPLOYEE_ID, CERTIFICATION_ID) COMMENT = 'Certifications held by employees',
    skill_requirement AS RETAIL_BON.PEOPLE.ROLE_SKILL_REQUIREMENT PRIMARY KEY (ROLE_ID, SKILL_ID) COMMENT = 'Skills and minimum proficiency each role requires',
    review AS RETAIL_BON.PEOPLE.PERFORMANCE_REVIEW PRIMARY KEY (REVIEW_ID) WITH SYNONYMS = ('performance review','appraisal') COMMENT = 'Half-year performance reviews',
    review_keyword AS RETAIL_BON.PEOPLE.PERFORMANCE_REVIEW_KEYWORD COMMENT = 'Keywords extracted from reviews with AI_COMPLETE, mapped to skills, certifications, responsibilities and behaviors',
    task AS RETAIL_BON.PEOPLE.EMPLOYEE_TASK_OUTCOME PRIMARY KEY (TASK_ID)
      WITH SYNONYMS = ('activity','work performed','task execution') COMMENT = 'Operational tasks performed by employees with incident flags'
  )
  RELATIONSHIPS (
    employee_to_role AS employee (ROLE_ID) REFERENCES role,
    employee_to_location AS employee (LOCATION_ID) REFERENCES location,
    employee_to_merchant AS employee (MERCHANT_ID) REFERENCES merchant,
    employee_skill_to_employee AS employee_skill (EMPLOYEE_ID) REFERENCES employee,
    employee_skill_to_skill AS employee_skill (SKILL_ID) REFERENCES skill,
    employee_cert_to_employee AS employee_cert (EMPLOYEE_ID) REFERENCES employee,
    employee_cert_to_certification AS employee_cert (CERTIFICATION_ID) REFERENCES certification,
    certification_to_skill AS certification (SKILL_ID) REFERENCES skill,
    skill_requirement_to_role AS skill_requirement (ROLE_ID) REFERENCES role,
    skill_requirement_to_skill AS skill_requirement (SKILL_ID) REFERENCES skill,
    review_to_employee AS review (EMPLOYEE_ID) REFERENCES employee,
    review_keyword_to_review AS review_keyword (REVIEW_ID) REFERENCES review,
    task_to_employee AS task (EMPLOYEE_ID) REFERENCES employee
  )
  FACTS (
    employee.missing_certs AS MISSING_MANDATORY_CERTS COMMENT = 'Mandatory role certifications the employee does not hold (active)',
    employee.skill_gaps AS SKILL_GAP_COUNT COMMENT = 'Required skills where proficiency is below the role minimum',
    employee_skill.proficiency_level AS PROFICIENCY,
    employee_cert.active_flag AS IFF(STATUS = 'ACTIVE', 1, 0),
    employee_cert.expired_flag AS IFF(STATUS = 'EXPIRED', 1, 0),
    skill_requirement.min_proficiency_level AS MIN_PROFICIENCY,
    review.rating_score AS RATING,
    review_keyword.gap_flag AS IFF(KEYWORD_TYPE = 'GAP' OR SENTIMENT = 'NEGATIVE', 1, 0),
    task.incident AS INCIDENT_FLAG,
    task.wrong_size_apparel AS WRONG_SIZE_APPAREL_FLAG,
    task.damaged AS DAMAGED_FLAG,
    task.late AS LATE_FLAG,
    task.pending_return AS PENDING_FLAG,
    task.short_receipt AS SHORT_RECEIPT_FLAG,
    task.lost_dispute AS LOST_DISPUTE_FLAG
  )
  DIMENSIONS (
    employee.employee_id AS EMPLOYEE_ID COMMENT = 'Employee identifier (conformed key; matches PICKED_BY/PACKED_BY/INSPECTED_BY/... columns)',
    employee.role_name AS ROLE_NAME WITH SYNONYMS = ('job title','role title'),
    employee.role_family AS ROLE_FAMILY,
    employee.role_level AS ROLE_LEVEL COMMENT = 'DIRECTOR, MANAGER, SPECIALIST, ANALYST, SUPERVISOR or ASSOCIATE',
    employee.worker_type AS WORKER_TYPE COMMENT = 'CORPORATE or FRONTLINE',
    employee.employment_type AS EMPLOYMENT_TYPE COMMENT = 'FULL_TIME, PART_TIME or SEASONAL',
    employee.shift_pattern AS SHIFT_PATTERN,
    employee.tenure_band AS TENURE_BAND COMMENT = '<1 yr, 1-3 yrs, 3-5 yrs, 5+ yrs',
    employee.manager_employee_id AS MANAGER_EMPLOYEE_ID COMMENT = 'Employee this person reports to',
    employee.is_active AS IS_ACTIVE,
    employee.has_apparel_sizing_cert AS HAS_APPAREL_SIZING_CERT = 1 WITH SYNONYMS = ('sizing certified') COMMENT = 'Holds an active Apparel Sizing and Fit Certification',
    employee.has_fragile_goods_cert AS HAS_FRAGILE_GOODS_CERT = 1 COMMENT = 'Holds an active Fragile Goods Packing Certification',
    employee.has_return_grading_cert AS HAS_RETURN_GRADING_CERT = 1 COMMENT = 'Holds an active Return Grading Certification',
    employee.has_receiving_cert AS HAS_RECEIVING_CERT = 1 COMMENT = 'Holds an active Receiving and Put-away Certification',
    employee.has_dispute_cert AS HAS_DISPUTE_CERT = 1 COMMENT = 'Holds an active Chargeback Dispute Specialist certification',
    employee.is_fully_certified AS MISSING_MANDATORY_CERTS = 0 COMMENT = 'TRUE when the employee holds every mandatory certification for the role',
    role.role_function AS FUNCTION WITH SYNONYMS = ('department function'),
    role.is_frontline_role AS IS_FRONTLINE,
    location.location_name AS LOCATION_NAME WITH SYNONYMS = ('site name'),
    location.location_type AS LOCATION_TYPE COMMENT = 'DISTRIBUTION_CENTER, FULFILLMENT_CENTER or RETAIL_STORE',
    location.location_region AS REGION,
    merchant.merchant_name AS MERCHANT_NAME WITH SYNONYMS = ('seller'),
    skill.skill_name AS SKILL_NAME,
    skill.skill_category AS SKILL_CATEGORY,
    certification.certification_name AS CERTIFICATION_NAME,
    certification.issuer AS ISSUER,
    employee_cert.cert_status AS STATUS COMMENT = 'ACTIVE or EXPIRED',
    employee_cert.expiry_date AS EXPIRY_DATE,
    review.review_period AS REVIEW_PERIOD COMMENT = '2025-H2 or 2026-H1',
    review.review_text AS REVIEW_TEXT,
    review_keyword.keyword AS KEYWORD,
    review_keyword.keyword_type AS KEYWORD_TYPE COMMENT = 'STRENGTH, GAP, SKILL or BEHAVIOR',
    review_keyword.sentiment AS SENTIMENT,
    review_keyword.canonical_entity_type AS CANONICAL_ENTITY_TYPE COMMENT = 'SKILL, CERTIFICATION, RESPONSIBILITY or BEHAVIOR',
    review_keyword.canonical_entity_id AS CANONICAL_ENTITY_ID,
    task.task_type AS TASK_TYPE COMMENT = 'PICK, PACK, RETURN_INSPECTION, PO_RECEIPT, PO_BUYING, REFUND_APPROVAL, CHARGEBACK_HANDLING',
    task.source_record_id AS SOURCE_RECORD_ID COMMENT = 'SHIPMENT_ID, RETURN_ID, PO_ID, REFUND_ID or CHARGEBACK_ID depending on TASK_TYPE',
    task.task_date AS TASK_DATE,
    task.task_month AS DATE_TRUNC('month', TASK_DATE)
  )
  METRICS (
    employee.employee_count AS COUNT(DISTINCT employee.EMPLOYEE_ID) WITH SYNONYMS = ('number of employees'),
    employee.active_headcount AS COUNT(DISTINCT IFF(employee.IS_ACTIVE, employee.EMPLOYEE_ID, NULL)),
    employee.certification_coverage AS AVG(IFF(employee.missing_certs = 0, 1, 0)) WITH SYNONYMS = ('fully certified rate','compliance rate')
      COMMENT = 'Share of employees holding every mandatory certification for their role',
    employee.employees_with_skill_gaps AS COUNT(DISTINCT IFF(employee.skill_gaps > 0, employee.EMPLOYEE_ID, NULL)),
    employee.total_skill_gaps AS SUM(employee.skill_gaps) WITH SYNONYMS = ('skill gap count'),
    employee.avg_skill_gaps AS AVG(employee.skill_gaps),
    employee_skill.avg_proficiency AS AVG(employee_skill.proficiency_level),
    employee_cert.active_certifications AS SUM(employee_cert.active_flag),
    employee_cert.expired_certifications AS SUM(employee_cert.expired_flag) WITH SYNONYMS = ('lapsed certifications'),
    review.review_count AS COUNT(review.REVIEW_ID),
    review.avg_rating AS AVG(review.rating_score) WITH SYNONYMS = ('average performance rating'),
    review_keyword.keyword_mentions AS COUNT(review_keyword.KEYWORD),
    review_keyword.gap_mentions AS SUM(review_keyword.gap_flag) COMMENT = 'Keywords flagged as gaps or negative',
    task.task_count AS COUNT(task.TASK_ID) WITH SYNONYMS = ('tasks performed','work volume'),
    task.incident_count AS SUM(task.incident),
    task.incident_rate AS AVG(task.incident) COMMENT = 'Share of tasks with an incident (wrong size, damage, pending return, short receipt, lost dispute)',
    task.wrong_size_return_rate AS AVG(task.wrong_size_apparel) WITH SYNONYMS = ('sizing error rate')
      COMMENT = 'Share of picks whose order had an Apparel WRONG_SIZE return (use with TASK_TYPE = PICK)',
    task.damage_return_rate AS AVG(task.damaged) COMMENT = 'Share of packs whose order had a DAMAGED return (use with TASK_TYPE = PACK)',
    task.late_task_rate AS AVG(task.late) COMMENT = 'Share of tasks on late shipments or late POs',
    task.pending_return_rate AS AVG(task.pending_return) COMMENT = 'Share of inspected returns still PENDING (use with TASK_TYPE = RETURN_INSPECTION)',
    task.short_receipt_rate AS AVG(task.short_receipt) COMMENT = 'Share of POs short-received (use with TASK_TYPE = PO_RECEIPT)',
    task.dispute_loss_rate AS AVG(task.lost_dispute) COMMENT = 'Share of chargebacks lost (use with TASK_TYPE = CHARGEBACK_HANDLING)'
  )
  COMMENT = 'People layer: employees (no PII), roles, skills, certifications, role requirements, performance reviews and AI-extracted keywords, and operational tasks with outcomes. Join to other domains on EMPLOYEE_ID.';

-- =====================================================================
-- 8. PROCESS: GOVERNANCE DOCUMENTS, ACTIVITIES, CONTROLS, EXECUTIONS & INCIDENTS
--    (run after 10-13 process scripts)
-- =====================================================================
CREATE OR REPLACE SEMANTIC VIEW RETAIL_BON.PROCESS.PROCESS_SV
  TABLES (
    process AS RETAIL_BON.PROCESS.PROCESS PRIMARY KEY (PROCESS_ID)
      WITH SYNONYMS = ('business process','workflow') COMMENT = 'Business processes defined by governance documents',
    activity AS RETAIL_BON.PROCESS.ACTIVITY PRIMARY KEY (ACTIVITY_ID)
      WITH SYNONYMS = ('process step','procedure step') COMMENT = 'Activities (steps) of each process with the role that performs them',
    document AS RETAIL_BON.PROCESS.GOVERNANCE_DOCUMENT PRIMARY KEY (DOC_ID)
      WITH SYNONYMS = ('SOP','policy','standard','work instruction') COMMENT = 'Versioned governance documents (PDFs on @GOVERNANCE_DOCS)',
    control AS RETAIL_BON.PROCESS.CONTROL PRIMARY KEY (CONTROL_ID)
      WITH SYNONYMS = ('process control','check') COMMENT = 'Controls on activities, with effective and retired dates',
    failure_mode AS RETAIL_BON.PROCESS.FAILURE_MODE PRIMARY KEY (FAILURE_MODE_ID) COMMENT = 'Known ways an activity fails, with the data signal that detects it',
    doc_keyword AS RETAIL_BON.PROCESS.DOCUMENT_KEYWORD COMMENT = 'Keywords extracted from governance PDFs with AI_PARSE_DOCUMENT + AI_COMPLETE, mapped to process/people entities',
    execution AS RETAIL_BON.PROCESS.ACTIVITY_EXECUTION PRIMARY KEY (EXECUTION_ID)
      WITH SYNONYMS = ('activity execution','work performed') COMMENT = 'Each executed activity: performer, source record, SOP version in force and certification check',
    incident AS RETAIL_BON.PROCESS.PROCESS_INCIDENT PRIMARY KEY (INCIDENT_ID)
      WITH SYNONYMS = ('process failure','process issue','defect') COMMENT = 'Detected process failures with responsible employee, SOP version and primary root cause',
    performer AS RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE PRIMARY KEY (EMPLOYEE_ID) COMMENT = 'Employee who executed the activity (PEOPLE reference)',
    responsible AS RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE PRIMARY KEY (EMPLOYEE_ID) COMMENT = 'Employee responsible for the incident (PEOPLE reference)',
    lineage AS RETAIL_BON.PROCESS.ACTIVITY_LINEAGE PRIMARY KEY (PO_ID, PRODUCT_ID)
      WITH SYNONYMS = ('upstream impact','cross-process impact') COMMENT = 'Late/short PO lines -> stockouts at the destination -> shipments from that location within 30 days',
    supplier AS RETAIL_BON.ORDERS_SUPPLY_CHAIN.SUPPLIER PRIMARY KEY (SUPPLIER_ID) COMMENT = 'Supplier (conformed reference)'
  )
  RELATIONSHIPS (
    activity_to_process AS activity (PROCESS_ID) REFERENCES process,
    process_to_document AS process (GOVERNING_DOC_ID) REFERENCES document,
    control_to_activity AS control (ACTIVITY_ID) REFERENCES activity,
    failure_mode_to_activity AS failure_mode (ACTIVITY_ID) REFERENCES activity,
    keyword_to_document AS doc_keyword (DOC_ID) REFERENCES document,
    execution_to_activity AS execution (ACTIVITY_ID) REFERENCES activity,
    execution_to_performer AS execution (EMPLOYEE_ID) REFERENCES performer,
    incident_to_failure_mode AS incident (FAILURE_MODE_ID) REFERENCES failure_mode,
    incident_to_responsible AS incident (RESPONSIBLE_EMPLOYEE_ID) REFERENCES responsible,
    lineage_to_supplier AS lineage (SUPPLIER_ID) REFERENCES supplier
  )
  FACTS (
    activity.sla_hours AS SLA_HOURS,
    execution.incident AS INCIDENT_FLAG,
    execution.certified AS PERFORMER_CERTIFIED COMMENT = '1 = performer held the required certification on the execution date; NULL when none required',
    execution.controls_in_force AS PROCESS_CONTROLS_IN_FORCE,
    incident.responsible_certified_flag AS RESPONSIBLE_CERTIFIED,
    incident.size_check_retired_flag AS SIZE_CHECK_RETIRED,
    lineage.stockout_days AS STOCKOUT_DAYS,
    lineage.impacted_shipments AS IMPACTED_SHIPMENTS,
    lineage.impacted_late_shipments AS IMPACTED_LATE_SHIPMENTS,
    lineage.late_flag AS IS_LATE,
    lineage.short_flag AS IS_SHORT
  )
  DIMENSIONS (
    process.process_id AS PROCESS_ID,
    process.process_name AS PROCESS_NAME WITH SYNONYMS = ('process'),
    process.process_area AS PROCESS_AREA,
    activity.activity_id AS ACTIVITY_ID,
    activity.activity_name AS ACTIVITY_NAME WITH SYNONYMS = ('step name'),
    activity.sequence_no AS SEQUENCE_NO,
    activity.performed_by_role_id AS PERFORMED_BY_ROLE_ID COMMENT = 'Role expected to perform the activity (conformed key to PEOPLE.ROLE)',
    activity.executing_system AS EXECUTING_SYSTEM COMMENT = 'E-COMMERCE, WMS, ERP or PAYMENT GATEWAY',
    document.doc_code AS DOC_CODE WITH SYNONYMS = ('document code','SOP code'),
    document.doc_title AS TITLE,
    document.doc_type AS DOC_TYPE COMMENT = 'SOP, POLICY, STANDARD, SLA or WORK_INSTRUCTION',
    document.doc_version AS VERSION,
    document.effective_date AS EFFECTIVE_DATE,
    control.control_name AS CONTROL_NAME,
    control.control_type AS CONTROL_TYPE COMMENT = 'CERTIFICATION_REQUIRED, QUALITY_CHECK, DUAL_APPROVAL or SYSTEM_VALIDATION',
    control.control_effective_from AS EFFECTIVE_FROM,
    control.control_retired_on AS RETIRED_ON COMMENT = 'Date the control stopped being in force (NULL = still active)',
    control.required_certification_id AS REQUIRED_CERTIFICATION_ID,
    failure_mode.failure_mode_name AS FAILURE_MODE_NAME WITH SYNONYMS = ('failure type','issue type'),
    failure_mode.severity AS SEVERITY,
    failure_mode.detection_signal AS DETECTION_SIGNAL,
    doc_keyword.keyword AS KEYWORD,
    doc_keyword.keyword_type AS KEYWORD_TYPE,
    doc_keyword.section_ref AS SECTION_REF,
    doc_keyword.canonical_entity_type AS CANONICAL_ENTITY_TYPE,
    doc_keyword.canonical_entity_id AS CANONICAL_ENTITY_ID,
    execution.task_type AS TASK_TYPE COMMENT = 'PICK, PACK, PO_RECEIPT, PO_BUYING, RETURN_INSPECTION, REFUND_APPROVAL, REFUND_SECOND_APPROVAL, CHARGEBACK_HANDLING, ATTRIBUTE_ENTRY',
    execution.source_record_id AS SOURCE_RECORD_ID COMMENT = 'SHIPMENT_ID, RETURN_ID, PO_ID, REFUND_ID, CHARGEBACK_ID or PRODUCT_ID:ATTRIBUTE_NAME',
    execution.execution_date AS EXECUTION_DATE,
    execution.execution_month AS DATE_TRUNC('month', EXECUTION_DATE),
    execution.employee_id AS EMPLOYEE_ID COMMENT = 'Performer (conformed key to PEOPLE)',
    execution.governing_sop_version AS GOVERNING_SOP_VERSION WITH SYNONYMS = ('SOP version in force') COMMENT = 'Version of the process governing document in force on the execution date',
    execution.is_certified AS PERFORMER_CERTIFIED = 1 COMMENT = 'Performer held the certification the activity requires',
    performer.performer_role AS ROLE_NAME,
    performer.performer_tenure AS TENURE_BAND,
    incident.incident_failure_mode AS FAILURE_MODE_NAME,
    incident.incident_activity AS ACTIVITY_NAME,
    incident.incident_process AS PROCESS_NAME,
    incident.incident_date AS INCIDENT_DATE,
    incident.incident_month AS DATE_TRUNC('month', INCIDENT_DATE),
    incident.incident_sop_version AS GOVERNING_SOP_VERSION,
    incident.primary_root_cause AS PRIMARY_ROOT_CAUSE WITH SYNONYMS = ('root cause','cause')
      COMMENT = 'PROCESS (control retired/skipped), PEOPLE (uncertified performer), DATA (manual attribute) or UPSTREAM (supplier) cause',
    incident.responsible_employee_id AS RESPONSIBLE_EMPLOYEE_ID COMMENT = 'Responsible employee (for refunds, the first approver)',
    incident.incident_source_record AS SOURCE_RECORD_ID,
    incident.incident_product_id AS PRODUCT_ID,
    incident.responsible_is_certified AS RESPONSIBLE_CERTIFIED = 1,
    responsible.responsible_role AS ROLE_NAME,
    responsible.responsible_tenure AS TENURE_BAND,
    lineage.po_id AS PO_ID,
    lineage.lineage_product_id AS PRODUCT_ID,
    lineage.lineage_location_id AS LOCATION_ID,
    lineage.buyer_employee_id AS BUYER_EMPLOYEE_ID,
    lineage.expected_receipt_date AS EXPECTED_RECEIPT_DATE,
    lineage.first_stockout_date AS FIRST_STOCKOUT_DATE,
    supplier.supplier_name AS SUPPLIER_NAME WITH SYNONYMS = ('vendor')
  )
  METRICS (
    process.process_count AS COUNT(process.PROCESS_ID),
    activity.activity_count AS COUNT(activity.ACTIVITY_ID),
    control.control_count AS COUNT(control.CONTROL_ID),
    control.retired_control_count AS COUNT(IFF(control.RETIRED_ON IS NOT NULL, control.CONTROL_ID, NULL)),
    doc_keyword.keyword_mentions AS COUNT(doc_keyword.KEYWORD),
    execution.execution_count AS COUNT(execution.EXECUTION_ID) WITH SYNONYMS = ('activity volume'),
    execution.execution_incident_rate AS AVG(execution.incident) WITH SYNONYMS = ('failure rate')
      COMMENT = 'Share of executions with an incident',
    execution.certified_execution_rate AS AVG(execution.certified) COMMENT = 'Share of executions (that require a certification) done by a certified performer',
    incident.incident_count AS COUNT(incident.INCIDENT_ID) WITH SYNONYMS = ('number of incidents','process failures'),
    incident.uncertified_incident_share AS AVG(IFF(incident.responsible_certified_flag = 0, 1, 0))
      COMMENT = 'Share of incidents where the responsible employee lacked the required certification',
    lineage.late_short_po_lines AS COUNT(lineage.PO_ID) COMMENT = 'Late or short PO lines followed by a stockout',
    lineage.total_stockout_days AS SUM(lineage.stockout_days),
    lineage.total_impacted_late_shipments AS SUM(lineage.impacted_late_shipments) COMMENT = 'Late customer shipments from the stocked-out location within 30 days'
  )
  COMMENT = 'Process layer: governance documents (versioned SOPs/policies), processes, activities, controls and failure modes, plus each activity execution (who, which record, which SOP version) and detected incidents with root cause. Joins to People on EMPLOYEE_ID and to retail data on SOURCE_RECORD_ID / PRODUCT_ID / PO_ID.';
