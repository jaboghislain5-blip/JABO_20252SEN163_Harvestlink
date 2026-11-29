# HarvestLink Rwanda — Phase II Data Dictionary and Raw-Field Mapping

**Course:** INSY 8311 — Database Development with PL/SQL  
**Student:** JABO Ghislain | **Student ID:** 20252SEN163 | **Group:** I

## 1. Scope and notation

This is a **logical** data dictionary. It intentionally does not specify Oracle data types or sizes; those belong to the implementation phase. `PK` means primary key, `FK` means foreign key, and `UQ` means unique alternate key. `Required?` describes the proposed target design; `Conditional` means the source/business process may legitimately omit the value. NISR survey data and HarvestLink operational transactions have different provenance and remain separate.

The NISR section is based on the source CSV and metadata. The source metadata describes `CropCategory` as “Crop name”; the observed 21 values behave as category labels (78 crop names each map to one value), but confirm the exact label meaning against the NISR questionnaire/codebook before implementation. The cooperative section is a proposed logical design derived from the approved HarvestLink BPMN. Operational test transactions must be labelled `SYNTHETIC_TEST_DATA` and must never be presented as NISR observations. The source `s1q6` is a Farmer ID/LSF ID; it is pseudonymized in the shareable processed copy while the exact source value is retained only in the untouched raw file.

## 2. NISR normalized logical data dictionary

### PROVINCE

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| province_id | Generated logical identifier for one province. | Yes | Yes | Derived |
| province_name | Province name as supplied by NISR. | Yes | Yes | s1q1 |

### DISTRICT

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| district_id | Generated logical identifier for one district. | Yes | Yes | Derived |
| province_id | Province containing this district. | Yes | No | FK → PROVINCE |
| source_district_label | Original NISR district name and code label. | Yes | Yes within province | s1q2 |

### SURVEY_SEGMENT

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| segment_id | NISR IDQUEST segment identifier. | Yes | Yes | Segment_ID |
| district_id | District to which the segment belongs. | Yes | No | FK → DISTRICT |
| stratum | Survey stratum label. | Yes | No | s1q3 |
| source_segment_number | Segment/LSF number; not globally unique. | Yes | No | s1q4 |

### SURVEY_FARMER

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| segment_id | Segment containing the farmer identifier. | Yes | Composite PK/FK | Segment_ID |
| farmer_local_id | Farmer/LSF ID within the segment; not globally unique. | Yes | Composite PK | s1q6; pseudonymized as F-codes in the shareable derivative |
| farmer_type | Farmer/LSF type, stable for this key in the source file. | Yes | No | s1q7 |

### PLOT

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| segment_id | Survey segment containing the plot. | Yes | Composite PK/FK | Segment_ID |
| farmer_local_id | Farmer who manages the plot. | Yes | Composite PK/FK | s1q6; uses the same pseudonymized key as SURVEY_FARMER in the shareable derivative |
| plot_no | Plot number within the farmer/segment. | Yes | Composite PK | s2q1 |
| plot_area_sqm | Plot area in square metres. | Yes | No | s2q2 |
| organic_fertilizer_used_on_plot | Whether organic fertilizer was used on this plot. | Conditional | No | s3q3 |
| inorganic_fertilizer_used_on_plot | Whether inorganic fertilizer was used on this plot. | Conditional | No | s3q9 |
| micronutrients_used_on_plot | Whether micro-nutrients were used on this plot. | Conditional | No | s3q17 |
| pesticide_fungicide_used_on_plot | Whether pesticide/fungicide was used on this plot. | Conditional | No | s3q19 |
| erosion_degree | Reported degree of erosion on the plot. | Conditional | No | s4q1 |
| anti_erosion_activity_on_plot | Whether anti-erosion activity exists on this plot. | Conditional | No | s4q3 |
| anti_erosion_done_current_season | Whether anti-erosion activity occurred this season. | Conditional | No | s4q4 |
| plot_in_land_consolidation_site | Whether the plot is in a land-consolidated site. | Conditional | No | s4q6 |
| mechanical_equipment_used_on_plot | Whether mechanical equipment was used on this plot. | Conditional | No | s4q9 |
| ploughing_animals_used_on_plot | Whether ploughing animals were used on this plot. | Conditional | No | s4q10_1 |
| tractor_used_on_plot | Whether a ploughing tractor was used on this plot. | Conditional | No | s4q11_1 |
| other_mechanical_equipment_used_on_plot | Whether other mechanical equipment was used on this plot. | Conditional | No | s4q12_1 |
| plot_irrigated_current_season | Whether this plot was irrigated this season. | Conditional | No | s4q15 |
| interview_date | Date of interview for this plot. | Yes | No | s5q12; convert from DD/MM/YYYY text |
| plot_sampling_weight | NISR plot sampling weight. | Yes | No | plot_weight |

### CROP_CATEGORY

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| category_id | Generated logical identifier for a crop category. | Yes | Yes | Derived |
| category_name | NISR crop category label. | Yes | Yes | CropCategory |

### CROP

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| crop_id | Generated logical identifier for one NISR crop option. | Yes | Yes | Derived |
| source_crop_name | Crop option label selected in the questionnaire. | Yes | Yes | s2q4; 78 distinct option labels |
| category_id | Category assigned to the crop option. | Yes | No | FK → CROP_CATEGORY; CropCategory |

### PLOT_CROP_OBSERVATION

**Alternate business key (unique in the assessed source file):** `(segment_id, farmer_local_id, plot_no, crop_id, source_crop_name_specification)`. The source `id` remains the primary key and is retained unchanged; the conditional “Other” specification is part of the observation identity when present.

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| source_observation_id | Original NISR production-row identifier. | Yes | Yes | id; source PK |
| segment_id | Segment for this crop observation. | Yes | No | FK → SURVEY_SEGMENT; Segment_ID |
| farmer_local_id | Farmer local ID in the segment. | Yes | No | FK → SURVEY_FARMER; s1q6 |
| plot_no | Plot number for this observation. | Yes | No | FK → PLOT; s2q1 |
| crop_id | Crop option selected for this observation. | Yes | No | FK → CROP; s2q4 |
| source_crop_name_specification | Free-text crop name when an “Other” option is selected; belongs to this crop observation. | Conditional | No | s2q4_o |
| source_farmer_gender_response | Gender response retained at source-row grain due 3 farmer-key conflicts. | Conditional | No | s1q8 |
| source_farmer_age_response | Age response retained at source-row grain due 7 farmer-key conflicts. | Conditional | No | s1q9 |
| source_farmer_responded_self | Self-response answer retained at source-row grain due 9 farmer-key conflicts. | Conditional | No | s1q14 |
| source_respondent_relationship | Relationship response retained at source-row grain due 2 farmer-key conflicts. | Conditional | No | s1q17 |
| source_respondent_relationship_other | Other relationship free text. | Conditional | No | s1q17_o |
| source_number_of_main_crops | Number of main crops reported; 13 plot-key conflicts retained pending review. | Conditional | No | s2q3 |
| source_organic_fertilizer_any_plot | Farmer-level answer: organic fertilizer used on any plot; conflicting farmer-key groups. | Conditional | No | s3q1 |
| source_inorganic_fertilizer_any_plot | Farmer-level answer: inorganic fertilizer used on any plot; conflicting farmer-key groups. | Conditional | No | s3q7 |
| source_micronutrients_any_plot | Farmer-level answer: micro-nutrients used on any plot; conflicting farmer-key groups. | Conditional | No | s3q16 |
| source_pesticide_fungicide_any_plot | Farmer-level answer: pesticide/fungicide used on any plot; conflicting farmer-key groups. | Conditional | No | s3q18 |
| source_anti_erosion_any_plot | Farmer-level answer: anti-erosion activity on any plot; conflicting farmer-key groups. | Conditional | No | s4q2 |
| source_mechanical_equipment_any_plot | Farmer-level answer: equipment used on any plot; conflicting farmer-key groups. | Conditional | No | s4q8 |
| source_irrigation_any_plot | Farmer-level answer: irrigation on any plot; conflicting farmer-key groups. | Conditional | No | s4q14 |
**Individual crop-production response columns** (each source field has its own logical column; `Conditional` reflects blanks in the source and may follow questionnaire skip logic):

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| s2q5 | Number of plants in this plot (for perennial crops) | Conditional | No | s2q5 |
| s2q6 | Number of plants to be harvested in this agricultural season (for perennial crops) | Conditional | No | s2q6 |
| s2q7 | Sowing date | Yes | No | s2q7 |
| s2q8 | Expected period for crop harvesting | Yes | No | s2q8 |
| s2q9 | Did you use improved seed for this crop in any of your plots in this season? | Conditional | No | s2q9 |
| s2q10 | Where did improved seeds sown come from? | Conditional | No | s2q10 |
| s2q10_o | Where did improved seeds sown come from?, (specify) | Conditional | No | s2q10_o |
| s2q11 | Type of seeds sown in this plot | Conditional | No | s2q11 |
| s2q12 | Is the seed sown in this plot for the current season? | Conditional | No | s2q12 |
| s2q13_1 | Unit of traditional seeds | Conditional | No | s2q13_1 |
| s2q13_2 | Quantity Sown | Conditional | No | s2q13_2 |
| s2q14 | Quantity of traditional seeds purchased and sown in the plot | Conditional | No | s2q14 |
| s2q15 | Amount spent for the purchase of traditional seeds for this plot (Rwf) | Conditional | No | s2q15 |
| s2q16_1 | Unit of improved seeds | Conditional | No | s2q16_1 |
| s2q16_2 | Quantity Sown | Conditional | No | s2q16_2 |
| s2q17 | Quantity of improved seeds purchased and sown in this plot | Conditional | No | s2q17 |
| s2q18 | Amount spent for the purchase of improved seeds sown in this plot(Rwf) | Conditional | No | s2q18 |
| s2q19_1 | Unit of measurement | Conditional | No | s2q19_1 |
| s2q19_2 | Quantity already harvested in measurement unit | Conditional | No | s2q19_2 |
| s2q19_3 | Quantity already harvested (in Kg) | Conditional | No | s2q19_3 |
| s2q20_1 | Remaining quantity to be harvested in measurement unit | Conditional | No | s2q20_1 |
| s2q20_2 | Remaining quantity to be harvested(in Kg) | Conditional | No | s2q20_2 |
| s2q21 | Total quantity of harvest for this season (in Kg) | Conditional | No | s2q21 |
| s2q22 | Total quantity of harvest for this crop during the current season (Kg) | Conditional | No | s2q22 |
| s2q23 | Compare the production of this crop with its production in the same last season | Conditional | No | s2q23 |
| s2q25 | Qty of production transformed/to be transformed (Kg) | Conditional | No | s2q25 |
| s2q25_1 | Qty transformed & used as food | Conditional | No | s2q25_1 |
| s2q25_2 | Qty transformed & used as drink | Conditional | No | s2q25_2 |
| s2q25_3 | Qty transformed & used in other way | Conditional | No | s2q25_3 |
| s2q26 | Qty of production that has been sold/to be sold?(Kg) | Conditional | No | s2q26 |
| s2q27 | On which market this crop was sold? | Conditional | No | s2q27 |
| s2q28 | What was the selling price per kilogram? (Rwf/Kg) | Conditional | No | s2q28 |
| s2q29 | Qty that has been used/to be used by the household (auto consumption)? | Conditional | No | s2q29 |
| s2q30 | Qty of production used/to be used as wage for hired labour? (Kg) | Conditional | No | s2q30 |
| s2q31 | Qty of production used /to be used as farm rent? (Kg) | Conditional | No | s2q31 |
| s2q32 | Qty of production offered/to be offered as a gift?(Kg) | Conditional | No | s2q32 |
| s2q33 | Q.2.33 Qty of production exchanged/ to be exchanged with other things? (Kg) | Conditional | No | s2q33 |
| s2q34 | Qty of production used/to be used as seeds?(Kg) | Conditional | No | s2q34 |
| s2q35 | Qty of production used/to be used as fodder?(Kg) | Conditional | No | s2q35 |
| s2q36 | Qty of production stored/to be stored(Kg) | Conditional | No | s2q36 |
| s2q37 | What is the storage facility used during this agricultural season? | Conditional | No | s2q37 |
| s2q38 | Quantity of production stored in public storage (kg) | Conditional | No | s2q38 |
| s2q39 | Qty of this crop what is the quantity that has been lost? | Conditional | No | s2q39 |
| s2q40 | Qty of production used/to be used in any other way not mentioned before? | Conditional | No | s2q40 |
| s2q41 | Qty of crop stollen at farm level? (kg) | Conditional | No | s2q41 |
| s2q42 | Qty of crop damaged by insects or pests at farm level? (kg) | Conditional | No | s2q42 |
| s2q43 | Qty of crop lost due to birds or other animals? (kg) | Conditional | No | s2q43 |
| s2q44 | Qty of crop’s stalks fallen to the ground? (kg) | Conditional | No | s2q44 |
| s2q45 | Qty of crop lost during harvesting procedures? (kg) | Conditional | No | s2q45 |
| s2q46 | Qty of crop production lost in the transport of produce?(kg) | Conditional | No | s2q46 |
| s2q47 | Qty of crop production lost during storage procedures? | Conditional | No | s2q47 |
| s2q48 | Qty lost during harvest processing? (kg) | Conditional | No | s2q48 |
| s2q49 | Qty of harvest lost during packaging? (kg) | Conditional | No | s2q49 |
| s2q50 | Qty of harvest lost at sales? (kg) | Conditional | No | s2q50 |

### PLOT_CROP_EXPLANATION

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| source_observation_id | Observation whose production-comparison explanation is recorded. | Yes | Composite PK/FK | FK → PLOT_CROP_OBSERVATION |
| sequence_no | Original explanation slot order (1, 2 or 3). | Yes | Composite PK | s2q24_a/b/c position |
| explanation_text | One explanation why production differed from last season. | Yes | No | s2q24_a, s2q24_b, s2q24_c |

### COOPERATIVE

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| cooperative_id | Unique cooperative identifier. | Yes | Yes | Operational data |
| cooperative_code | Cooperative business code. | Yes | Yes | Operational data |
| cooperative_name | Registered/display cooperative name. | Yes | No | Operational data |
| status | Active/inactive status. | Yes | No | Operational data |

### COOPERATIVE_MEMBER

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| member_id | Unique cooperative member identifier. | Yes | Yes | Operational data |
| cooperative_id | Cooperative to which the member belongs. | Yes | No | FK → COOPERATIVE |
| member_code | Member code unique within a cooperative. | Yes | Yes within cooperative | Operational data |
| member_name | Member display name. | Yes | No | Operational data |
| contact_details | Optional contact details for cooperative operations. | No | No | Operational data |
| status | Membership status. | Yes | No | Operational data |

### SYSTEM_USER

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| user_id | Unique system user identifier. | Yes | Yes | Operational data |
| cooperative_id | Cooperative context for the user. | Yes | No | FK → COOPERATIVE |
| username | Login name. | Yes | Yes | Operational data |
| display_name | User display name. | Yes | No | Operational data |
| role | Receiving, Inventory or Management role. | Yes | No | Operational data |
| is_active | Whether the account is active. | Yes | No | Operational data |

### COOP_CROP

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| coop_crop_id | Unique cooperative crop identifier. | Yes | Yes | Operational data |
| cooperative_id | Cooperative that handles the crop. | Yes | No | FK → COOPERATIVE |
| crop_name | Crop name used in cooperative operations. | Yes | Yes within cooperative | Operational data |
| unit_of_measure | Standard stock unit for the crop (for example kg). | Yes | No | Operational data |
| is_active | Whether the crop is currently handled. | Yes | No | Operational data |

### STORAGE_LOCATION

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| location_id | Unique storage-location identifier. | Yes | Yes | Operational data |
| cooperative_id | Cooperative owning/using this location. | Yes | No | FK → COOPERATIVE |
| location_code | Location code unique within cooperative. | Yes | Yes within cooperative | Operational data |
| location_name | Storage area/warehouse name. | Yes | No | Operational data |
| location_type | Warehouse, store, drying area, etc. | Yes | No | Operational data |
| is_active | Whether the location is active. | Yes | No | Operational data |

### PRODUCE_RECEIPT

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| receipt_id | Unique receipt identifier. | Yes | Yes | Operational data |
| cooperative_id | Cooperative receiving the produce. | Yes | No | FK → COOPERATIVE |
| member_id | Member delivering the produce. | Yes | No | FK → COOPERATIVE_MEMBER |
| receipt_number | Human-readable receipt number, unique within cooperative. | Yes | Yes within cooperative | Operational data |
| received_at | Date and time produce was received. | Yes | No | Operational data |
| received_by_user_id | User who inspected/recorded the receipt. | Yes | No | FK → SYSTEM_USER |
| receipt_status | Draft, accepted, rejected or posted status. | Yes | No | Operational data |
| inspection_notes | Optional inspection notes. | No | No | Operational data |

### RECEIPT_DETAIL

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| receipt_detail_id | Unique line identifier within a produce receipt. | Yes | Yes | Operational data |
| receipt_id | Receipt containing this line. | Yes | No | FK → PRODUCE_RECEIPT |
| coop_crop_id | Crop received. | Yes | No | FK → COOP_CROP |
| accepted_quantity | Accepted quantity after inspection/weighing. | Yes | No | Operational data |
| unit_of_measure | Unit used for this receipt line. | Yes | No | Operational data |
| quality_note | Optional crop quality/condition note. | No | No | Operational data |

### STOCK_MOVEMENT

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| movement_id | Unique stock movement identifier. | Yes | Yes | Operational data |
| coop_crop_id | Crop moved. | Yes | No | FK → COOP_CROP |
| from_location_id | Source location; absent for a receipt into stock. | Conditional | No | FK → STORAGE_LOCATION |
| to_location_id | Destination location; absent for an issue out of stock. | Conditional | No | FK → STORAGE_LOCATION |
| movement_type | Receipt, transfer, issue or approved adjustment. | Yes | No | Operational data |
| quantity | Quantity moved; must be positive. | Yes | No | Operational data |
| unit_of_measure | Unit used for the movement. | Yes | No | Operational data |
| moved_at | Date/time of movement. | Yes | No | Operational data |
| recorded_by_user_id | User recording the movement. | Yes | No | FK → SYSTEM_USER |
| receipt_detail_id | Receipt detail that originated this movement, when applicable. | No | No | Optional FK → RECEIPT_DETAIL |
| reference_note | Optional explanation/reference. | No | No | Operational data |

### PHYSICAL_STOCK_COUNT

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| count_id | Unique physical count event identifier. | Yes | Yes | Operational data |
| cooperative_id | Cooperative being counted. | Yes | No | FK → COOPERATIVE |
| count_number | Human-readable count number unique within cooperative. | Yes | Yes within cooperative | Operational data |
| counted_at | Date/time of physical count. | Yes | No | Operational data |
| count_status | Open, submitted, reviewed or closed. | Yes | No | Operational data |
| created_by_user_id | User who initiated the count. | Yes | No | FK → SYSTEM_USER |
| reviewed_by_user_id | Manager reviewing the count, when reviewed. | No | No | Optional FK → SYSTEM_USER |

### COUNT_DETAIL

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| count_detail_id | Unique line identifier within a count. | Yes | Yes | Operational data |
| count_id | Physical count containing this line. | Yes | No | FK → PHYSICAL_STOCK_COUNT |
| location_id | Location physically counted. | Yes | No | FK → STORAGE_LOCATION |
| coop_crop_id | Crop physically counted. | Yes | No | FK → COOP_CROP |
| counted_quantity | Quantity physically counted. | Yes | No | Operational data |
| unit_of_measure | Unit used for the count line. | Yes | No | Operational data |
| unique_count_line | One line per count, location and crop. | Yes | Yes (count_id + location_id + coop_crop_id) | Business alternate key |

### STOCK_RECONCILIATION

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| reconciliation_id | Unique reconciliation identifier. | Yes | Yes | Operational data |
| count_detail_id | Count line being reconciled; one reconciliation per count line. | Yes | Yes | Unique FK → COUNT_DETAIL |
| book_quantity_snapshot | System-recorded quantity at count time. | Yes | No | Operational data |
| variance_quantity | Difference between physical and book quantity; preferably derived. | Derived | No | Computed from count detail and book quantity |
| discrepancy_status | No discrepancy / discrepancy found. | Yes | No | Operational data |
| investigation_status | Not required, pending, investigated or closed. | Yes | No | Operational data |
| investigation_findings | Explanation from an investigation, if one was required. | No | No | Operational data |
| loss_confirmed | Whether investigation confirmed an actual loss. | Conditional | No | Operational data |
| reviewed_by_user_id | Manager confirming the reconciliation decision. | No | No | Optional FK → SYSTEM_USER |
| reviewed_at | Date/time reconciliation was reviewed. | No | No | Operational data |

### LOSS_RECORD

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| loss_id | Unique confirmed-loss identifier. | Yes | Yes | Operational data |
| reconciliation_id | Reconciliation that established the loss. | Yes | No | FK → STOCK_RECONCILIATION |
| loss_quantity | Confirmed lost quantity. | Yes | No | Operational data |
| unit_of_measure | Unit used for the loss quantity. | Yes | No | Operational data |
| loss_reason | Confirmed reason/cause of loss. | Yes | No | Operational data |
| confirmed_at | Date/time loss was confirmed. | Yes | No | Operational data |
| confirmed_by_user_id | User/manager confirming the loss. | Yes | No | FK → SYSTEM_USER |
| notes | Optional supporting notes. | No | No | Operational data |

### AUDIT_LOG

| Column | Meaning | Required? | Unique? | Source / relationship |
|---|---|---|---|---|
| audit_id | Unique audit event identifier. | Yes | Yes | Operational data |
| user_id | User who performed the action. | Yes | No | FK → SYSTEM_USER |
| event_type | Create, update, approve, reverse or other recorded action. | Yes | No | Operational data |
| entity_name | Name of affected entity/table. | Yes | No | Operational data |
| record_key | Key of affected record, stored as an audit reference. | Yes | No | Operational data; generic reference |
| event_at | Date/time of event. | Yes | No | Operational data |
| old_value_summary | Optional summary of previous value. | No | No | Operational data |
| new_value_summary | Optional summary of new value. | No | No | Operational data |


## 3. Raw-field mapping — all 98 source columns

Every column in `sas_2024_seasonB_production.csv` is mapped below. No raw source column is dropped in this logical design. Blank counts are from the unmodified CSV; blank values may reflect questionnaire skip logic and should not automatically be treated as errors.

| Raw field | Source meaning (NISR metadata) | Target table.column | Blank cells | Nonblank cells | Mapping / Phase IV note |
| --- | --- | --- | --- | --- | --- |
| id | Primary Key | PLOT_CROP_OBSERVATION.source_observation_id | 0 | 35584 | Retain NISR source primary key; unique in the file. |
| Segment_ID | IDQUEST | SURVEY_SEGMENT.segment_id | 0 | 35584 | Retain as the source segment identifier and reference it from farmer, plot and observation records. |
| s1q1 | Province | PROVINCE.province_name | 0 | 35584 | One province label per source value; create a generated province key in the logical model. |
| s1q2 | District name & code | DISTRICT.source_district_label | 0 | 35584 | Preserve the combined district name/code label; do not parse the code until the source codebook confirms its structure. |
| s1q3 | Stratum | SURVEY_SEGMENT.stratum | 0 | 35584 | Trailing spaces occur in 29,332 values; trim only during Phase IV cleaning. |
| s1q4 | Segment/LSF Number | SURVEY_SEGMENT.source_segment_number | 0 | 35584 | Not unique by itself; preserve as a segment attribute. |
| s1q6 | Farmer ID/LSF ID | SURVEY_FARMER.farmer_local_id | 0 | 35584 | Composite identifier with Segment_ID; not globally unique by itself. Pseudonymized in the shareable derivative. |
| s1q7 | Farmer/LSF type | SURVEY_FARMER.farmer_type | 0 | 35584 | Consistent within each Segment_ID + farmer-local-ID group in this file. |
| s1q8 | Gender | PLOT_CROP_OBSERVATION.source_farmer_gender_response | 712 | 34872 | Do not consolidate to farmer: 3 farmer-key groups have conflicting non-null values. |
| s1q9 | Age | PLOT_CROP_OBSERVATION.source_farmer_age_response | 723 | 34861 | Do not consolidate to farmer: 7 farmer-key groups have conflicting non-null values. |
| s1q14 | Did the farmer respond him/herself? | PLOT_CROP_OBSERVATION.source_farmer_responded_self | 5 | 35579 | Do not consolidate to farmer: 9 farmer-key groups have conflicting non-null values. |
| s2q1 | Plot No | PLOT.plot_no | 0 | 35584 | Part of composite plot key: Segment_ID + farmer-local-ID + plot number. |
| s1q17 | Relationship of respondent to the farmer | PLOT_CROP_OBSERVATION.source_respondent_relationship | 25286 | 10298 | Do not consolidate to farmer: 2 farmer-key groups have conflicting non-null values. |
| s1q17_o | Other Relationship of respondent to the farmer | PLOT_CROP_OBSERVATION.source_respondent_relationship_other | 35170 | 414 | Retain source wording; it is a conditional free-text response. |
| s2q2 | Plot area(sqm) | PLOT.plot_area_sqm | 0 | 35584 | Stable for the identified plot in the source file. |
| s2q3 | Number of main crops to be surveyed on during this agricultural season in the plot. | PLOT_CROP_OBSERVATION.source_number_of_main_crops | 0 | 35584 | 13 plot-key groups have conflicting values; retain at source-observation grain pending review. |
| s2q4 | Crop name | CROP.source_crop_name | 0 | 35584 | 21 trailing-space values; trim in Phase IV, not in raw file. |
| s2q4_o | Crop name (specify) | PLOT_CROP_OBSERVATION.source_crop_name_specification | 35496 | 88 | Conditional specification for an “Other” crop option; retain exact wording. |
| CropCategory | Crop name | CROP_CATEGORY.category_name | 0 | 35584 | 21 distinct categories; each of the 78 source crop names maps to one category in this file. |
| s2q5 | Number of plants in this plot (for perennial crops) | PLOT_CROP_OBSERVATION.s2q5 | 22814 | 12770 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q6 | Number of plants to be harvested in this agricultural season (for perennial crops) | PLOT_CROP_OBSERVATION.s2q6 | 23343 | 12241 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q7 | Sowing date | PLOT_CROP_OBSERVATION.s2q7 | 0 | 35584 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q8 | Expected period for crop harvesting | PLOT_CROP_OBSERVATION.s2q8 | 0 | 35584 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q9 | Did you use improved seed for this crop in any of your plots in this season? | PLOT_CROP_OBSERVATION.s2q9 | 7 | 35577 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q10 | Where did improved seeds sown come from? | PLOT_CROP_OBSERVATION.s2q10 | 32492 | 3092 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q10_o | Where did improved seeds sown come from?, (specify) | PLOT_CROP_OBSERVATION.s2q10_o | 35522 | 62 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q11 | Type of seeds sown in this plot | PLOT_CROP_OBSERVATION.s2q11 | 7 | 35577 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q12 | Is the seed sown in this plot for the current season? | PLOT_CROP_OBSERVATION.s2q12 | 7 | 35577 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q13_1 | Unit of traditional seeds | PLOT_CROP_OBSERVATION.s2q13_1 | 16726 | 18858 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q13_2 | Quantity Sown | PLOT_CROP_OBSERVATION.s2q13_2 | 19701 | 15883 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q14 | Quantity of traditional seeds purchased and sown in the plot | PLOT_CROP_OBSERVATION.s2q14 | 19706 | 15878 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q15 | Amount spent for the purchase of traditional seeds for this plot (Rwf) | PLOT_CROP_OBSERVATION.s2q15 | 26558 | 9026 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q16_1 | Unit of improved seeds | PLOT_CROP_OBSERVATION.s2q16_1 | 32862 | 2722 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q16_2 | Quantity Sown | PLOT_CROP_OBSERVATION.s2q16_2 | 32927 | 2657 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q17 | Quantity of improved seeds purchased and sown in this plot | PLOT_CROP_OBSERVATION.s2q17 | 32927 | 2657 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q18 | Amount spent for the purchase of improved seeds sown in this plot(Rwf) | PLOT_CROP_OBSERVATION.s2q18 | 32994 | 2590 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q19_1 | Unit of measurement | PLOT_CROP_OBSERVATION.s2q19_1 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q19_2 | Quantity already harvested in measurement unit | PLOT_CROP_OBSERVATION.s2q19_2 | 906 | 34678 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q19_3 | Quantity already harvested (in Kg) | PLOT_CROP_OBSERVATION.s2q19_3 | 906 | 34678 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q20_1 | Remaining quantity to be harvested in measurement unit | PLOT_CROP_OBSERVATION.s2q20_1 | 906 | 34678 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q20_2 | Remaining quantity to be harvested(in Kg) | PLOT_CROP_OBSERVATION.s2q20_2 | 906 | 34678 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q21 | Total quantity of harvest for this season (in Kg) | PLOT_CROP_OBSERVATION.s2q21 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q22 | Total quantity of harvest for this crop during the current season (Kg) | PLOT_CROP_OBSERVATION.s2q22 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q23 | Compare the production of this crop with its production in the same last season | PLOT_CROP_OBSERVATION.s2q23 | 969 | 34615 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q24_a | Explanation1 | PLOT_CROP_EXPLANATION.explanation_text | 10799 | 24785 | Split into zero-to-three child rows per source observation, with sequence 1/2/3; blank slots create no child row. |
| s2q24_b | Explanation2 | PLOT_CROP_EXPLANATION.explanation_text | 25874 | 9710 | Split into zero-to-three child rows per source observation, with sequence 1/2/3; blank slots create no child row. |
| s2q24_c | Explanation3 | PLOT_CROP_EXPLANATION.explanation_text | 33295 | 2289 | Split into zero-to-three child rows per source observation, with sequence 1/2/3; blank slots create no child row. |
| s2q25 | Qty of production transformed/to be transformed (Kg) | PLOT_CROP_OBSERVATION.s2q25 | 956 | 34628 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q25_1 | Qty transformed & used as food | PLOT_CROP_OBSERVATION.s2q25_1 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q25_2 | Qty transformed & used as drink | PLOT_CROP_OBSERVATION.s2q25_2 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q25_3 | Qty transformed & used in other way | PLOT_CROP_OBSERVATION.s2q25_3 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q26 | Qty of production that has been sold/to be sold?(Kg) | PLOT_CROP_OBSERVATION.s2q26 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q27 | On which market this crop was sold? | PLOT_CROP_OBSERVATION.s2q27 | 17926 | 17658 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q28 | What was the selling price per kilogram? (Rwf/Kg) | PLOT_CROP_OBSERVATION.s2q28 | 16727 | 18857 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q29 | Qty that has been used/to be used by the household (auto consumption)? | PLOT_CROP_OBSERVATION.s2q29 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q30 | Qty of production used/to be used as wage for hired labour? (Kg) | PLOT_CROP_OBSERVATION.s2q30 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q31 | Qty of production used /to be used as farm rent? (Kg) | PLOT_CROP_OBSERVATION.s2q31 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q32 | Qty of production offered/to be offered as a gift?(Kg) | PLOT_CROP_OBSERVATION.s2q32 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q33 | Q.2.33 Qty of production exchanged/ to be exchanged with other things? (Kg) | PLOT_CROP_OBSERVATION.s2q33 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q34 | Qty of production used/to be used as seeds?(Kg) | PLOT_CROP_OBSERVATION.s2q34 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q35 | Qty of production used/to be used as fodder?(Kg) | PLOT_CROP_OBSERVATION.s2q35 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q36 | Qty of production stored/to be stored(Kg) | PLOT_CROP_OBSERVATION.s2q36 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q37 | What is the storage facility used during this agricultural season? | PLOT_CROP_OBSERVATION.s2q37 | 34612 | 972 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q38 | Quantity of production stored in public storage (kg) | PLOT_CROP_OBSERVATION.s2q38 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q39 | Qty of this crop what is the quantity that has been lost? | PLOT_CROP_OBSERVATION.s2q39 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q40 | Qty of production used/to be used in any other way not mentioned before? | PLOT_CROP_OBSERVATION.s2q40 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q41 | Qty of crop stollen at farm level? (kg) | PLOT_CROP_OBSERVATION.s2q41 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q42 | Qty of crop damaged by insects or pests at farm level? (kg) | PLOT_CROP_OBSERVATION.s2q42 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q43 | Qty of crop lost due to birds or other animals? (kg) | PLOT_CROP_OBSERVATION.s2q43 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q44 | Qty of crop’s stalks fallen to the ground? (kg) | PLOT_CROP_OBSERVATION.s2q44 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q45 | Qty of crop lost during harvesting procedures? (kg) | PLOT_CROP_OBSERVATION.s2q45 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q46 | Qty of crop production lost in the transport of produce?(kg) | PLOT_CROP_OBSERVATION.s2q46 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q47 | Qty of crop production lost during storage procedures? | PLOT_CROP_OBSERVATION.s2q47 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q48 | Qty lost during harvest processing? (kg) | PLOT_CROP_OBSERVATION.s2q48 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q49 | Qty of harvest lost during packaging? (kg) | PLOT_CROP_OBSERVATION.s2q49 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s2q50 | Qty of harvest lost at sales? (kg) | PLOT_CROP_OBSERVATION.s2q50 | 905 | 34679 | Crop-specific survey response; retain source value and conditional nulls. |
| s3q1 | Did you use organic fertilizer in any of your plots during this season? | PLOT_CROP_OBSERVATION.source_organic_fertilizer_any_plot | 1 | 35583 | Question refers to any farmer plot, but conflicting values occur within farmer-key groups; retain per source row pending review. |
| s3q3 | Have you used organic fertilizer in this plot during this season? | PLOT.organic_fertilizer_used_on_plot | 6820 | 28764 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s3q7 | Did you use inorganic fertilizer in any of your plots during this season? | PLOT_CROP_OBSERVATION.source_inorganic_fertilizer_any_plot | 1 | 35583 | Question refers to any farmer plot, but conflicting values occur within farmer-key groups; retain per source row pending review. |
| s3q9 | Have you used inorganic fertilizer in this plot during this season? | PLOT.inorganic_fertilizer_used_on_plot | 18122 | 17462 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s3q16 | Did you use any type of micro-nutrients in any of your plots in this season | PLOT_CROP_OBSERVATION.source_micronutrients_any_plot | 1 | 35583 | Question refers to any farmer plot, but conflicting values occur within farmer-key groups; retain per source row pending review. |
| s3q17 | Did you use any type of micro-nutrients in this plot during this season? | PLOT.micronutrients_used_on_plot | 35321 | 263 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s3q18 | Did you use pesticide/Fungicide in any of your plots during this season? | PLOT_CROP_OBSERVATION.source_pesticide_fungicide_any_plot | 1 | 35583 | Question refers to any farmer plot, but conflicting values occur within farmer-key groups; retain per source row pending review. |
| s3q19 | Have you used pesticide/Fungicide in this plot during this current season? | PLOT.pesticide_fungicide_used_on_plot | 25550 | 10034 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s4q1 | What is the degree of erosion on this plot? | PLOT.erosion_degree | 1 | 35583 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s4q2 | Is there any anti-erosion activity in any of your plots? | PLOT_CROP_OBSERVATION.source_anti_erosion_any_plot | 1 | 35583 | Question refers to any farmer plot, but conflicting values occur within farmer-key groups; retain per source row pending review. |
| s4q3 | Is there any anti-erosion activity on this plot? | PLOT.anti_erosion_activity_on_plot | 3861 | 31723 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s4q4 | Were these anti-erosion activities done during the current agricultural season? | PLOT.anti_erosion_done_current_season | 8271 | 27313 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s4q6 | Is this plot located in land consolidated site in this season? | PLOT.plot_in_land_consolidation_site | 1 | 35583 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s4q8 | Did you use any mechanical equipment for agriculture activities in any of your plots during this agricultural season? | PLOT_CROP_OBSERVATION.source_mechanical_equipment_any_plot | 1 | 35583 | Question refers to any farmer plot, but conflicting values occur within farmer-key groups; retain per source row pending review. |
| s4q9 | Did you use any mechanical equipment for agriculture activities on this plot during this agricultural season? | PLOT.mechanical_equipment_used_on_plot | 35233 | 351 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s4q10_1 | Have you used ploughing animals (oxen) in this plot during this season? | PLOT.ploughing_animals_used_on_plot | 35394 | 190 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s4q11_1 | Have you used a ploughing tractor in this plot during this season? | PLOT.tractor_used_on_plot | 35394 | 190 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s4q12_1 | Have you used any other mechanical equipment not mentioned in this plot during this season? | PLOT.other_mechanical_equipment_used_on_plot | 35398 | 186 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s4q14 | Did you practice irrigation in any of your plots during this agricultural season? | PLOT_CROP_OBSERVATION.source_irrigation_any_plot | 1 | 35583 | Question refers to any farmer plot, but conflicting values occur within farmer-key groups; retain per source row pending review. |
| s4q15 | Has this plot been irrigated during this agricultural season? | PLOT.plot_irrigated_current_season | 31271 | 4313 | Stable within the identified plot in this source file; preserve missing/conditional values. |
| s5q12 | Date of interview | PLOT.interview_date | 0 | 35584 | Text date in DD/MM/YYYY; all 35,584 non-null values parsed successfully; convert to DATE in Phase IV. |
| plot_weight | plot_weight | PLOT.plot_sampling_weight | 0 | 35584 | Stable within the identified plot in this source file; preserve missing/conditional values. |

## 4. Key and relationship summary

### NISR survey model

- `PROVINCE` 1:M `DISTRICT`; a district belongs to one province.
- `DISTRICT` 1:M `SURVEY_SEGMENT`; each segment maps to one district.
- `SURVEY_SEGMENT` 1:M `SURVEY_FARMER`; farmer-local IDs are only unique within a segment.
- `SURVEY_FARMER` 1:M `PLOT`; plot number is only unique within its farmer/segment.
- `PLOT` 1:M `PLOT_CROP_OBSERVATION`; a plot can have several crop observations.
- `CROP_CATEGORY` 1:M `CROP`; one crop option maps to one category in this dataset.
- `CROP` 1:M `PLOT_CROP_OBSERVATION`.
- `PLOT_CROP_OBSERVATION` 1:M `PLOT_CROP_EXPLANATION`; zero to three explanation rows are possible.

### HarvestLink operational model

- `COOPERATIVE` 1:M members, system users, crop catalog entries, storage locations, receipts and physical stock counts.
- `COOPERATIVE_MEMBER` 1:M `PRODUCE_RECEIPT`; one receipt has one delivering member.
- `PRODUCE_RECEIPT` 1:M `RECEIPT_DETAIL`; each detail identifies one cooperative crop and accepted quantity.
- `RECEIPT_DETAIL` 1:M `STOCK_MOVEMENT` where receipt-origin movements are recorded; other movement types may have no receipt detail.
- `COOP_CROP` 1:M receipt details, stock movements and count details.
- `STORAGE_LOCATION` 1:M stock movements (as source or destination) and count details.
- `PHYSICAL_STOCK_COUNT` 1:M `COUNT_DETAIL`.
- `COUNT_DETAIL` 1:0..1 `STOCK_RECONCILIATION` (a count line may not yet be reconciled; at most one reconciliation is proposed per line).
- `STOCK_RECONCILIATION` 1:0..M `LOSS_RECORD`; records exist only for confirmed loss events.
- `SYSTEM_USER` 1:M operational events and audit entries.

## 5. Relationships, cardinality and optionality (crow’s-foot)

`1` means exactly one; `0..1` means optional one; `0..*` means zero or many; `1..*` means one or many. The parent may have zero or many child records unless stated otherwise. Every mandatory child foreign key refers to exactly one parent. The ERD uses crow’s-foot markers with an optional circle where the minimum is zero.

### NISR survey/reference model

| Parent | Child | Parent-to-child cardinality | Child-to-parent participation | Explanation |
|---|---|---:|---|---|
| PROVINCE | DISTRICT | 0..* | Each district has exactly 1 province | A province may have many districts; each district belongs to one province. |
| DISTRICT | SURVEY_SEGMENT | 0..* | Each segment has exactly 1 district | Each survey segment belongs to one district. |
| SURVEY_SEGMENT | SURVEY_FARMER | 0..* | Each survey farmer has exactly 1 segment | Farmer-local IDs are interpreted within their segment. |
| SURVEY_FARMER | PLOT | 0..* | Each plot has exactly 1 farmer/segment | Plot number is scoped to the farmer within the segment. |
| PLOT | PLOT_CROP_OBSERVATION | 1..* | Each observation has exactly 1 plot | A plot represented in this production file has at least one crop observation. |
| CROP_CATEGORY | CROP | 1..* | Each crop option has exactly 1 category | Observed categories each contain at least one crop option. |
| CROP | PLOT_CROP_OBSERVATION | 0..* | Each observation has exactly 1 crop option | One crop option may occur on many plots. |
| PLOT_CROP_OBSERVATION | PLOT_CROP_EXPLANATION | 0..3 | Each explanation has exactly 1 observation | The source has three explanation slots; blank slots create no child row. |

### HarvestLink cooperative-operational model

| Parent | Child / relationship role | Parent-to-child cardinality | Child-to-parent participation | Explanation |
|---|---|---:|---|---|
| COOPERATIVE | COOPERATIVE_MEMBER | 0..* | Each member has exactly 1 cooperative | Member codes are unique within a cooperative. |
| COOPERATIVE | SYSTEM_USER | 0..* | Each user has exactly 1 cooperative | User accounts are scoped to a cooperative. |
| COOPERATIVE | COOP_CROP | 0..* | Each crop catalog entry has exactly 1 cooperative | Cooperative crop catalogue is distinct from NISR CROP. |
| COOPERATIVE | STORAGE_LOCATION | 0..* | Each location has exactly 1 cooperative | Storage locations belong to one cooperative. |
| COOPERATIVE | PRODUCE_RECEIPT | 0..* | Each receipt has exactly 1 cooperative | Each receipt belongs to the receiving cooperative. |
| COOPERATIVE | PHYSICAL_STOCK_COUNT | 0..* | Each count has exactly 1 cooperative | Each count belongs to the cooperative being counted. |
| COOPERATIVE_MEMBER | PRODUCE_RECEIPT | 0..* | Each receipt identifies exactly 1 delivering member | One member may deliver through many receipts. |
| SYSTEM_USER | PRODUCE_RECEIPT (received by) | 0..* | Each receipt has exactly 1 receiving user | A receipt must be inspected/recorded by a user. |
| PRODUCE_RECEIPT | RECEIPT_DETAIL | 0..* | Each detail belongs to exactly 1 receipt | Draft receipts may temporarily have no lines; a posted receipt must have at least one. |
| COOP_CROP | RECEIPT_DETAIL | 0..* | Each detail has exactly 1 cooperative crop | Each receipt line identifies one crop. |
| RECEIPT_DETAIL | STOCK_MOVEMENT (receipt-origin) | 0..* | Each movement references 0..1 receipt detail | A movement may be a transfer, issue or adjustment without a receipt origin. |
| COOP_CROP | STOCK_MOVEMENT | 0..* | Each movement has exactly 1 cooperative crop | Each stock movement affects one crop. |
| STORAGE_LOCATION | STOCK_MOVEMENT (source) | 0..* | Each movement has 0..1 source location | Receipts into stock may have no source location. |
| STORAGE_LOCATION | STOCK_MOVEMENT (destination) | 0..* | Each movement has 0..1 destination location | Issues out of stock may have no destination location. |
| SYSTEM_USER | STOCK_MOVEMENT (recorded by) | 0..* | Each movement has exactly 1 recording user | Every movement records its responsible user. |
| PHYSICAL_STOCK_COUNT | COUNT_DETAIL | 0..* | Each count detail belongs to exactly 1 count | Open counts may be created before details are entered. |
| STORAGE_LOCATION | COUNT_DETAIL | 0..* | Each count detail identifies exactly 1 location | A count line is location-specific. |
| COOP_CROP | COUNT_DETAIL | 0..* | Each count detail identifies exactly 1 crop | One line represents one crop at one location in one count. |
| COUNT_DETAIL | STOCK_RECONCILIATION | 0..1 | Each reconciliation refers to exactly 1 count detail | A count line may be pending reconciliation; at most one reconciliation is proposed per line. |
| STOCK_RECONCILIATION | LOSS_RECORD | 0..* | Each loss record refers to exactly 1 reconciliation | Loss records are created only after investigation confirms a real loss. |
| SYSTEM_USER | PHYSICAL_STOCK_COUNT (created by) | 0..* | Each count has exactly 1 creator | Count initiation is attributable to a user. |
| SYSTEM_USER | PHYSICAL_STOCK_COUNT (reviewed by) | 0..* | Each count has 0..1 reviewer | Review is optional until the count is reviewed. |
| SYSTEM_USER | STOCK_RECONCILIATION (reviewed by) | 0..* | Each reconciliation has 0..1 reviewer | A reviewer is recorded when review occurs. |
| SYSTEM_USER | LOSS_RECORD (confirmed by) | 0..* | Each loss record has exactly 1 confirming user | A loss must be confirmed by an authorized user. |
| SYSTEM_USER | AUDIT_LOG | 0..* | Each audit entry has exactly 1 user | The logical design attributes each audit event to a system user. |

**Cross-entity validation rules:** the receipt member and receiving user must belong to the same cooperative as the receipt; count-detail location and crop must belong to the count’s cooperative; source/destination locations and crop on a stock movement must belong to the same cooperative. These cross-row rules will be implemented and tested in Phase IV/V.

## 6. Business rules reflected in the design

1. A receipt contains one or more receipt-detail lines.
2. A stock movement must identify a crop, positive quantity, movement type, time, and responsible user. A transfer identifies source and destination locations; receipt and issue movements may have only one side.
3. A count event contains count lines, each for one crop at one location.
4. A reconciliation compares the book quantity snapshot with the physical count. Variance can be calculated from these values.
5. If no discrepancy exists, the process bypasses investigation and creates no loss record.
6. A discrepancy is not automatically a loss. Investigation must establish the cause; only a confirmed loss creates a `LOSS_RECORD`.
7. Power BI reporting should read approved views/queries. The dashboard and scheduled synchronization are not transactional entities and do not require their own tables in this ERD.
8. NISR survey farmer identifiers are not cooperative member identifiers. No direct relationship between `SURVEY_FARMER` and `COOPERATIVE_MEMBER` is assumed.

## 7. Data conversion and quality checklist for Phase IV

- Convert `s5q12` from `DD/MM/YYYY` text to a date after loading validation; the assessment parsed all 35,584 values successfully.
- Trim whitespace in `s1q3` (29,332 trailing-space values) and `s2q4` (21 trailing-space values) only during cleaning; keep the original CSV unchanged.
- Keep `s2q7` and `s2q8` as categorical period labels; they are not single dates.
- Keep conditional blanks and document the questionnaire skip logic. Do not replace them indiscriminately with zero or “No”.
- Investigate the conflicting farmer-level/plot-level groups documented in `normalization.md` before consolidating attributes into parent records.
- `s1q2` combines district name and code; parse into separate elements only when an authoritative data dictionary rule is available.
- Numeric values are already represented as numeric in the downloaded CSV; no numeric-text conversion was identified.

## 8. Design boundaries

No Oracle types, sizes, sequences, constraints or PL/SQL are defined here. Those are implementation decisions for later phases. The ERD is logical and describes the survey-reference model and the cooperative-operational model separately.

# Phase IV — Oracle Physical Data Dictionary and Design

**Project:** HarvestLink Rwanda — Cooperative Stock Reconciliation and Post-Harvest Loss Monitoring System  
**Student:** JABO Ghislain  
**Student ID:** 20252SEN163  
**Group:** I  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Database:** Oracle Database 21c XE  
**PDB:** `I_20252SEN163_JABO_HARVEST_DB`  
**Database user:** `JABO_ADMIN`

---

## 9. Purpose and physical design conventions

This section extends my Phase II logical data dictionary into an Oracle 21c physical design.

I maintain two separate data models:

1. The NISR survey/reference model, which stores real agricultural survey observations.
2. The HarvestLink cooperative-operational model, which stores cooperative inventory activities.

The NISR survey data are not cooperative warehouse transactions. Any cooperative operational records created for demonstrations and testing must be clearly labelled `SYNTHETIC_TEST_DATA`.

### 9.1 Tablespaces

| Database object | Tablespace | Purpose |
|---|---|---|
| Permanent project tables | `HARVEST_DATA` | Stores the table records. |
| Project indexes | `HARVEST_IDX` | Stores the explicitly created and constraint-supporting indexes. |
| Temporary operations | `HARVEST_TEMP` | Provides temporary storage for database operations. |

### 9.2 Object naming conventions

| Object | Naming convention | Example |
|---|---|---|
| Primary key | `pk_<table>` | `pk_cooperative` |
| Foreign key | `fk_<child>_<parent>` | `fk_receipt_detail_produce_receipt` |
| Unique constraint | `uq_<table>_<column>` | `uq_cooperative_code` |
| Check constraint | `ck_<table>_<column>` | `ck_loss_record_quantity` |
| Not-null constraint | `nn_<table>_<column>` | `nn_cooperative_name` |
| Index | `idx_<table>_<column>` | `idx_stock_movement_moved_at` |
| View | `vw_<purpose>` | `vw_daily_receipt_summary` |

All constraints will have explicit names. I will not rely on Oracle-generated constraint names such as `SYS_C...`.

### 9.3 Oracle data type decisions

| Data type | Purpose |
|---|---|
| `NUMBER(10)` | Integer identifiers and numeric keys. |
| `NUMBER(14,3)` | Agricultural and inventory quantities. |
| `NUMBER(14,2)` | Monetary amounts and prices. |
| `NUMBER(14,6)` | Sampling weights. |
| `VARCHAR2(n)` | Text, source labels and categorical responses. |
| `CHAR(1)` | Single-character flags. |
| `DATE` | Interview dates. |
| `TIMESTAMP` | Operational event dates and times. |

I use `NUMBER` rather than floating-point types for the final stored quantities so that decimal quantities can be represented consistently.

I preserve categorical survey answers as text. I do not automatically replace conditional blanks with zero or "No".

### 9.4 Primary-key strategy

I use generated identity identifiers for most reference and operational entities.

I retain the original NISR identifiers for `SURVEY_SEGMENT.segment_id` and `PLOT_CROP_OBSERVATION.source_observation_id`.

I use composite primary keys where the source identifier depends on more than one value:

- `SURVEY_FARMER`: `(segment_id, farmer_local_id)`
- `PLOT`: `(segment_id, farmer_local_id, plot_no)`
- `PLOT_CROP_EXPLANATION`: `(source_observation_id, sequence_no)`

The pseudonymized farmer-local identifier is stored as `VARCHAR2(30)` because the shareable working data uses stable F-codes within each survey segment.

---

## 10. Physical table definitions and Oracle data dictionary

The following definitions cover the 22 logical entities in my Phase II design.

For each table, I specify its purpose, normalization, primary key and the Oracle definition of every column.

### 10.1 PROVINCE

**Purpose:** Stores province reference values from the NISR survey.

**Normalization:** Province names are stored once instead of being repeated in every district record.

**Primary key:** `province_id`, a generated surrogate identifier.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| province_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_province` | Uniquely identifies each province. |
| province_name | VARCHAR2(100) | No | `nn_province_name`, `uq_province_name` | Stores the NISR province name and prevents duplicate province names. |

### 10.2 DISTRICT

**Purpose:** Stores district reference values and connects each district to a province.

**Normalization:** Province descriptions remain in `PROVINCE`, avoiding repeated province details.

**Primary key:** `district_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| district_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_district` | Uniquely identifies a district. |
| province_id | NUMBER(10) | No | `nn_district_province_id`, `fk_district_province` | Identifies the province containing the district. |
| source_district_label | VARCHAR2(120) | No | `nn_district_source_label` | Preserves the original NISR district name and code label. |

I enforce uniqueness on `(province_id, source_district_label)` using `uq_district_province_label`.

### 10.3 SURVEY_SEGMENT

**Purpose:** Stores NISR survey segment identifiers and their geographic relationships.

**Normalization:** District information is stored separately in `DISTRICT`.

**Primary key:** `segment_id`, retained from the NISR source.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| segment_id | NUMBER(10) | No | `pk_survey_segment` | Retains the original NISR survey segment identifier. |
| district_id | NUMBER(10) | No | `nn_survey_segment_district_id`, `fk_survey_segment_district` | Identifies the district containing the segment. |
| stratum | VARCHAR2(50) | No | `nn_survey_segment_stratum` | Stores the survey stratum label. |
| source_segment_number | NUMBER(5) | No | `nn_survey_segment_source_number` | Preserves the original numeric segment/LSF number from `s1q4`. |

### 10.4 SURVEY_FARMER

**Purpose:** Stores farmer/LSF identifiers within their respective survey segments.

**Normalization:** Farmer information is separated from plot information. The farmer-local identifier is not globally unique, so it is combined with the segment identifier.

**Primary key:** `(segment_id, farmer_local_id)`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| segment_id | NUMBER(10) | No | `pk_survey_farmer`, `fk_survey_farmer_survey_segment` | Identifies the farmer's survey segment and forms part of the composite primary key. |
| farmer_local_id | VARCHAR2(30) | No | `pk_survey_farmer` | Stores the pseudonymized farmer identifier within the segment. |
| farmer_type | VARCHAR2(80) | No | `nn_survey_farmer_farmer_type` | Records the NISR farmer/LSF type. |

### 10.5 PLOT

**Purpose:** Stores agricultural plot attributes for each farmer in a survey segment.

**Normalization:** Farmer attributes remain in `SURVEY_FARMER`, while plot-specific attributes are stored separately.

**Primary key:** `(segment_id, farmer_local_id, plot_no)`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| segment_id | NUMBER(10) | No | `pk_plot`, `fk_plot_survey_farmer` | Identifies the survey segment and forms part of the plot key. |
| farmer_local_id | VARCHAR2(30) | No | `pk_plot`, `fk_plot_survey_farmer` | Identifies the farmer responsible for the plot. |
| plot_no | NUMBER(5) | No | `pk_plot` | Identifies the plot within the farmer's segment. |
| plot_area_sqm | NUMBER(14,3) | No | `nn_plot_area_sqm`, `ck_plot_area_sqm` | Stores the plot area in square metres; negative values are not allowed. |
| organic_fertilizer_used_on_plot | VARCHAR2(50) | Yes | — | Stores the plot-level organic fertilizer response. |
| inorganic_fertilizer_used_on_plot | VARCHAR2(50) | Yes | — | Stores the plot-level inorganic fertilizer response. |
| micronutrients_used_on_plot | VARCHAR2(50) | Yes | — | Stores the plot-level micro-nutrient response. |
| pesticide_fungicide_used_on_plot | VARCHAR2(50) | Yes | — | Records the pesticide/fungicide response. |
| erosion_degree | VARCHAR2(100) | Yes | — | Records the reported degree of erosion. |
| anti_erosion_activity_on_plot | VARCHAR2(50) | Yes | — | Records whether anti-erosion activity exists on the plot. |
| anti_erosion_done_current_season | VARCHAR2(50) | Yes | — | Records whether anti-erosion activity occurred during the current season. |
| plot_in_land_consolidation_site | VARCHAR2(50) | Yes | — | Records the land-consolidation response. |
| mechanical_equipment_used_on_plot | VARCHAR2(50) | Yes | — | Records the use of mechanical equipment. |
| ploughing_animals_used_on_plot | VARCHAR2(50) | Yes | — | Records whether ploughing animals were used. |
| tractor_used_on_plot | VARCHAR2(50) | Yes | — | Records whether a ploughing tractor was used. |
| other_mechanical_equipment_used_on_plot | VARCHAR2(50) | Yes | — | Records the use of other mechanical equipment. |
| plot_irrigated_current_season | VARCHAR2(50) | Yes | — | Records whether the plot was irrigated in the current season. |
| interview_date | DATE | No | `nn_plot_interview_date` | Stores the NISR interview date converted from `DD/MM/YYYY`. |
| plot_sampling_weight | NUMBER(14,6) | No | `nn_plot_sampling_weight` | Stores the NISR plot sampling weight. |

The composite foreign key `(segment_id, farmer_local_id)` references `SURVEY_FARMER`.

### 10.6 CROP_CATEGORY

**Purpose:** Stores distinct NISR crop-category labels.

**Normalization:** Category descriptions are stored separately from crop options.

**Primary key:** `category_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| category_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_crop_category` | Uniquely identifies a crop category. |
| category_name | VARCHAR2(100) | No | `nn_crop_category_name`, `uq_crop_category_name` | Stores a distinct NISR crop-category label. |

### 10.7 CROP

**Purpose:** Stores distinct NISR crop options and their corresponding categories.

**Normalization:** Crop-category descriptions remain in `CROP_CATEGORY`, and each crop option refers to one category.

**Primary key:** `crop_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| crop_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_crop` | Uniquely identifies a crop option. |
| source_crop_name | VARCHAR2(150) | No | `nn_crop_source_crop_name`, `uq_crop_source_name` | Stores the original NISR crop-option label. |
| category_id | NUMBER(10) | No | `nn_crop_category_id`, `fk_crop_category` | Links the crop option to its category. |

### 10.8 PLOT_CROP_OBSERVATION

**Purpose:** Stores an NISR production observation for a specific crop on a specific plot.

**Normalization:** Plot, farmer and crop descriptions are held in their respective parent tables. This table retains the original NISR observation identifier. Repeating explanations are stored in `PLOT_CROP_EXPLANATION`.

**Primary key:** `source_observation_id`, retained from the NISR source.

**Foreign keys:**

- `(segment_id, farmer_local_id, plot_no)` references `PLOT`.
- `crop_id` references `CROP`.

I use the composite plot foreign key rather than adding separate redundant foreign keys to `SURVEY_SEGMENT` and `SURVEY_FARMER`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| source_observation_id | NUMBER(10) | No | `pk_plot_crop_observation` | Retains the original NISR production-row identifier. |
| segment_id | NUMBER(10) | No | `nn_observation_segment_id`, `fk_plot_crop_observation_plot` | Identifies the survey segment and forms part of the composite plot foreign key. |
| farmer_local_id | VARCHAR2(30) | No | `nn_observation_farmer_local_id`, `fk_plot_crop_observation_plot` | Identifies the farmer within the survey segment. |
| plot_no | NUMBER(5) | No | `nn_observation_plot_no`, `fk_plot_crop_observation_plot` | Identifies the plot associated with the observation. |
| crop_id | NUMBER(10) | No | `nn_observation_crop_id`, `fk_plot_crop_observation_crop` | Links the observation to its crop option. |
| source_crop_name_specification | VARCHAR2(250) | Yes | — | Stores the free-text crop name when an "Other" crop option is selected. |
| source_farmer_gender_response | VARCHAR2(50) | Yes | — | Retains the gender response at source-row level because some farmer-key groups have conflicting values. |
| source_farmer_age_response | NUMBER(5,2) | Yes | — | Retains the age response at source-row level without incorrectly merging conflicting values. |
| source_farmer_responded_self | VARCHAR2(30) | Yes | — | Preserves the response about whether the farmer answered personally. |
| source_respondent_relationship | VARCHAR2(100) | Yes | — | Records the relationship of the respondent to the farmer. |
| source_respondent_relationship_other | VARCHAR2(250) | Yes | — | Stores the additional relationship description when supplied. |
| source_number_of_main_crops | NUMBER(5) | Yes | — | Retains the reported number of main crops for the plot. |
| source_organic_fertilizer_any_plot | VARCHAR2(50) | Yes | — | Preserves the farmer-level organic fertilizer response at source-row level. |
| source_inorganic_fertilizer_any_plot | VARCHAR2(50) | Yes | — | Preserves the farmer-level inorganic fertilizer response at source-row level. |
| source_micronutrients_any_plot | VARCHAR2(50) | Yes | — | Preserves the farmer-level micro-nutrient response at source-row level. |
| source_pesticide_fungicide_any_plot | VARCHAR2(50) | Yes | — | Preserves the farmer-level pesticide/fungicide response. |
| source_anti_erosion_any_plot | VARCHAR2(50) | Yes | — | Preserves the farmer-level anti-erosion response. |
| source_mechanical_equipment_any_plot | VARCHAR2(50) | Yes | — | Preserves the farmer-level equipment-use response. |
| source_irrigation_any_plot | VARCHAR2(50) | Yes | — | Preserves the farmer-level irrigation response. |
| s2q5 | NUMBER(14,3) | Yes | — | Stores the number of plants in the plot for perennial crops. |
| s2q6 | NUMBER(14,3) | Yes | — | Stores the number of plants expected to be harvested. |
| s2q7 | VARCHAR2(100) | No | `nn_observation_s2q7` | Preserves the NISR sowing-date response in its supplied categorical representation. |
| s2q8 | VARCHAR2(100) | No | `nn_observation_s2q8` | Preserves the expected crop-harvesting period. |
| s2q9 | VARCHAR2(20) | Yes | — | Records whether improved seed was used. |
| s2q10 | VARCHAR2(100) | Yes | — | Records the source of improved seeds. |
| s2q10_o | VARCHAR2(250) | Yes | — | Stores the additional description of the improved-seed source. |
| s2q11 | VARCHAR2(100) | Yes | — | Records the type of seeds sown. |
| s2q12 | VARCHAR2(20) | Yes | — | Records whether the seed was intended for the current season. |
| s2q13_1 | VARCHAR2(30) | Yes | — | Stores the unit for traditional seed quantity. |
| s2q13_2 | NUMBER(14,3) | Yes | — | Stores the quantity of traditional seed sown. |
| s2q14 | NUMBER(14,3) | Yes | — | Stores the quantity of traditional seed purchased and sown. |
| s2q15 | NUMBER(14,2) | Yes | — | Stores the amount spent on traditional seeds in RWF. |
| s2q16_1 | VARCHAR2(30) | Yes | — | Stores the unit for improved seed quantity. |
| s2q16_2 | NUMBER(14,3) | Yes | — | Stores the quantity of improved seeds sown. |
| s2q17 | NUMBER(14,3) | Yes | — | Stores the quantity of improved seeds purchased and sown. |
| s2q18 | NUMBER(14,2) | Yes | — | Stores the amount spent on improved seeds in RWF. |
| s2q19_1 | VARCHAR2(30) | Yes | — | Stores the measurement unit for harvested quantity. |
| s2q19_2 | NUMBER(14,3) | Yes | — | Stores the harvested quantity in the selected measurement unit. |
| s2q19_3 | NUMBER(14,3) | Yes | — | Stores the harvested quantity converted to kilograms. |
| s2q20_1 | NUMBER(14,3) | Yes | — | Stores the remaining quantity to be harvested in the selected measurement unit. |
| s2q20_2 | NUMBER(14,3) | Yes | — | Stores the remaining quantity to be harvested in kilograms. |
| s2q21 | NUMBER(14,3) | Yes | — | Stores the reported total harvest quantity for the season. |
| s2q22 | NUMBER(14,3) | Yes | — | Stores the reported harvest quantity for the crop during the season. |
| s2q23 | VARCHAR2(100) | Yes | — | Preserves the categorical comparison with the previous season. |
| s2q25 | NUMBER(14,3) | Yes | — | Stores the quantity of production transformed or intended for transformation. |
| s2q25_1 | NUMBER(14,3) | Yes | — | Stores the quantity transformed and used as food. |
| s2q25_2 | NUMBER(14,3) | Yes | — | Stores the quantity transformed and used as drink. |
| s2q25_3 | NUMBER(14,3) | Yes | — | Stores the quantity transformed and used in other ways. |
| s2q26 | NUMBER(14,3) | Yes | — | Stores the quantity sold or intended for sale. |
| s2q27 | VARCHAR2(100) | Yes | — | Records the market where the crop was sold. |
| s2q28 | NUMBER(14,2) | Yes | — | Stores the selling price per kilogram in RWF. |
| s2q29 | NUMBER(14,3) | Yes | — | Stores the quantity used for household consumption. |
| s2q30 | NUMBER(14,3) | Yes | — | Stores the quantity used as wages for hired labour. |
| s2q31 | NUMBER(14,3) | Yes | — | Stores the quantity used as farm rent. |
| s2q32 | NUMBER(14,3) | Yes | — | Stores the quantity offered as gifts. |
| s2q33 | NUMBER(14,3) | Yes | — | Stores the quantity exchanged for other items. |
| s2q34 | NUMBER(14,3) | Yes | — | Stores the quantity used or reserved as seeds. |
| s2q35 | NUMBER(14,3) | Yes | — | Stores the quantity used or reserved as fodder. |
| s2q36 | NUMBER(14,3) | Yes | — | Stores the quantity stored or intended for storage. |
| s2q37 | VARCHAR2(100) | Yes | — | Records the storage facility used during the agricultural season. |
| s2q38 | NUMBER(14,3) | Yes | — | Stores the quantity placed in public storage. |
| s2q39 | NUMBER(14,3) | Yes | — | Stores the reported total quantity of crop lost. |
| s2q40 | NUMBER(14,3) | Yes | — | Stores production used in other ways not listed separately. |
| s2q41 | NUMBER(14,3) | Yes | — | Stores the quantity stolen at farm level. |
| s2q42 | NUMBER(14,3) | Yes | — | Stores the quantity damaged by insects or pests. |
| s2q43 | NUMBER(14,3) | Yes | — | Stores the quantity lost due to birds or other animals. |
| s2q44 | NUMBER(14,3) | Yes | — | Stores the quantity lost when crop stalks fall to the ground. |
| s2q45 | NUMBER(14,3) | Yes | — | Stores the quantity lost during harvesting. |
| s2q46 | NUMBER(14,3) | Yes | — | Stores the quantity lost during transport. |
| s2q47 | NUMBER(14,3) | Yes | — | Stores the quantity lost during storage. |
| s2q48 | NUMBER(14,3) | Yes | — | Stores the quantity lost during harvest processing. |
| s2q49 | NUMBER(14,3) | Yes | — | Stores the quantity lost during packaging. |
| s2q50 | NUMBER(14,3) | Yes | — | Stores the quantity lost during sales. |

The three source explanation fields `s2q24_a`, `s2q24_b` and `s2q24_c` are not stored in this table. They are moved into `PLOT_CROP_EXPLANATION` as separate child records.

The composite foreign key to `PLOT` preserves the exact plot identity and avoids redundant foreign keys to `SURVEY_SEGMENT` and `SURVEY_FARMER`.

### 10.9 PLOT_CROP_EXPLANATION

**Purpose:** Stores individual explanations supplied for crop-production comparisons.

**Normalization:** This table removes the repeating group created by the three source columns `s2q24_a`, `s2q24_b` and `s2q24_c`.

**Primary key:** `(source_observation_id, sequence_no)`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| source_observation_id | NUMBER(10) | No | `pk_plot_crop_explanation`, `fk_plot_crop_explanation_observation` | Identifies the parent crop observation. |
| sequence_no | NUMBER(1) | No | `pk_plot_crop_explanation`, `ck_explanation_sequence_no` | Preserves the original explanation position: 1, 2 or 3. |
| explanation_text | VARCHAR2(1000) | No | `nn_explanation_text` | Stores one explanation per child row. |

### 10.10 COOPERATIVE

**Purpose:** Stores cooperative master records for the operational prototype.

**Normalization:** Cooperative details are stored once and referenced by members, users, crops, locations and transactions.

**Primary key:** `cooperative_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| cooperative_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_cooperative` | Uniquely identifies the cooperative. |
| cooperative_code | VARCHAR2(30) | No | `nn_cooperative_code`, `uq_cooperative_code` | Provides a unique business reference for the cooperative. |
| cooperative_name | VARCHAR2(150) | No | `nn_cooperative_name` | Stores the cooperative's display or registered name. |
| status | VARCHAR2(20) DEFAULT 'ACTIVE' | No | `ck_cooperative_status` | Records whether the cooperative is active or inactive. |

### 10.11 COOPERATIVE_MEMBER

**Purpose:** Stores members belonging to each cooperative.

**Normalization:** Cooperative details remain in `COOPERATIVE`; member attributes are stored separately.

**Primary key:** `member_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| member_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_cooperative_member` | Uniquely identifies a cooperative member. |
| cooperative_id | NUMBER(10) | No | `nn_member_cooperative_id`, `fk_cooperative_member_cooperative` | Identifies the cooperative to which the member belongs. |
| member_code | VARCHAR2(30) | No | `nn_member_code` | Stores the member code, unique within a cooperative. |
| member_name | VARCHAR2(150) | No | `nn_member_name` | Stores the member's display name. |
| contact_details | VARCHAR2(250) | Yes | — | Stores optional member contact information. |
| status | VARCHAR2(20) DEFAULT 'ACTIVE' | No | `ck_member_status` | Records membership status. |

I enforce uniqueness on `(cooperative_id, member_code)` using `uq_cooperative_member_code`.

### 10.12 SYSTEM_USER

**Purpose:** Stores application users and their roles within a cooperative.

**Normalization:** User accounts are separated from cooperative master records and inventory transactions.

**Primary key:** `user_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| user_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_system_user` | Uniquely identifies an application user. |
| cooperative_id | NUMBER(10) | No | `nn_system_user_cooperative_id`, `fk_system_user_cooperative` | Identifies the cooperative context of the account. |
| username | VARCHAR2(50) | No | `nn_system_user_username`, `idx_system_user_username_upper` | Stores the login name. A unique function-based index will enforce case-insensitive uniqueness. |
| display_name | VARCHAR2(150) | No | `nn_system_user_display_name` | Stores the name displayed in the application. |
| role | VARCHAR2(30) | No | `ck_system_user_role` | Restricts the account to a defined application role. |
| is_active | CHAR(1) DEFAULT 'Y' | No | `ck_system_user_active` | Indicates whether the application account is active. |

### 10.13 COOP_CROP

**Purpose:** Stores the crop catalogue used by each cooperative.

**Normalization:** Cooperative crop records are separate from the NISR survey crop lookup because the models have different purposes.

**Primary key:** `coop_crop_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| coop_crop_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_coop_crop` | Uniquely identifies a cooperative crop. |
| cooperative_id | NUMBER(10) | No | `nn_coop_crop_cooperative_id`, `fk_coop_crop_cooperative` | Identifies the cooperative that handles the crop. |
| crop_name | VARCHAR2(100) | No | `nn_coop_crop_name` | Stores the crop name used by the cooperative. |
| unit_of_measure | VARCHAR2(30) | No | `nn_coop_crop_unit` | Defines the standard inventory unit for the crop. |
| is_active | CHAR(1) DEFAULT 'Y' | No | `ck_coop_crop_active` | Indicates whether the crop is active in the cooperative catalogue. |

I enforce uniqueness on `(cooperative_id, crop_name)` using `uq_coop_crop_name`.

### 10.14 STORAGE_LOCATION

**Purpose:** Stores warehouses, stores and drying areas belonging to cooperatives.

**Normalization:** Location details are stored once instead of being repeated in every stock movement.

**Primary key:** `location_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| location_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_storage_location` | Uniquely identifies a storage location. |
| cooperative_id | NUMBER(10) | No | `nn_storage_location_cooperative_id`, `fk_storage_location_cooperative` | Identifies the cooperative using the location. |
| location_code | VARCHAR2(30) | No | `nn_storage_location_code` | Provides a location code unique within the cooperative. |
| location_name | VARCHAR2(150) | No | `nn_storage_location_name` | Stores the location's display name. |
| location_type | VARCHAR2(30) | No | `ck_storage_location_type` | Identifies the type of storage facility. |
| is_active | CHAR(1) DEFAULT 'Y' | No | `ck_storage_location_active` | Indicates whether the location is active. |

I enforce uniqueness on `(cooperative_id, location_code)` using `uq_storage_location_code`.

### 10.15 PRODUCE_RECEIPT

**Purpose:** Stores header information for produce delivered to a cooperative.

**Normalization:** Receipt-level information is separated from individual crop lines in `RECEIPT_DETAIL`.

**Primary key:** `receipt_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| receipt_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_produce_receipt` | Uniquely identifies the receipt event. |
| cooperative_id | NUMBER(10) | No | `nn_receipt_cooperative_id`, `fk_produce_receipt_cooperative` | Identifies the receiving cooperative. |
| member_id | NUMBER(10) | No | `nn_receipt_member_id`, `fk_produce_receipt_cooperative_member` | Identifies the member delivering the produce. |
| receipt_number | VARCHAR2(30) | No | `nn_receipt_number` | Provides a human-readable receipt number unique within the cooperative. |
| received_at | TIMESTAMP | No | `nn_receipt_received_at` | Stores the date and time of receipt. |
| received_by_user_id | NUMBER(10) | No | `nn_receipt_received_by_user_id`, `fk_produce_receipt_system_user` | Identifies the user who inspected or recorded the receipt. |
| receipt_status | VARCHAR2(30) DEFAULT 'DRAFT' | No | `ck_receipt_status` | Records the receipt workflow status. |
| inspection_notes | VARCHAR2(1000) | Yes | — | Stores optional inspection notes. |

I enforce uniqueness on `(cooperative_id, receipt_number)` using `uq_produce_receipt_number`.

### 10.16 RECEIPT_DETAIL

**Purpose:** Stores individual crop lines associated with a produce receipt.

**Normalization:** Receipt header attributes remain in `PRODUCE_RECEIPT`, while each child row stores one crop and its accepted quantity.

**Primary key:** `receipt_detail_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| receipt_detail_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_receipt_detail` | Uniquely identifies one receipt line. |
| receipt_id | NUMBER(10) | No | `nn_receipt_detail_receipt_id`, `fk_receipt_detail_produce_receipt` | Links the line to its receipt header. |
| coop_crop_id | NUMBER(10) | No | `nn_receipt_detail_coop_crop_id`, `fk_receipt_detail_coop_crop` | Identifies the crop received. |
| accepted_quantity | NUMBER(14,3) | No | `ck_receipt_detail_quantity` | Stores the accepted quantity after inspection; it must be positive. |
| unit_of_measure | VARCHAR2(30) | No | `nn_receipt_detail_unit` | Stores the measurement unit for the line. |
| quality_note | VARCHAR2(500) | Yes | — | Records optional crop quality or condition information. |

### 10.17 STOCK_MOVEMENT

**Purpose:** Stores inventory movements, including receipts, transfers, issues and approved adjustments.

**Normalization:** Every movement is represented as an individual event. Crop and location descriptions are stored in their master tables.

**Primary key:** `movement_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| movement_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_stock_movement` | Uniquely identifies a stock movement. |
| coop_crop_id | NUMBER(10) | No | `nn_stock_movement_coop_crop_id`, `fk_stock_movement_coop_crop` | Identifies the crop affected by the movement. |
| from_location_id | NUMBER(10) | Yes | `fk_stock_movement_from_location` | Identifies the source location when produce leaves a location. |
| to_location_id | NUMBER(10) | Yes | `fk_stock_movement_to_location` | Identifies the destination location when produce enters a location. |
| movement_type | VARCHAR2(30) | No | `ck_stock_movement_type` | Identifies the kind of inventory event. |
| quantity | NUMBER(14,3) | No | `ck_stock_movement_quantity` | Stores the positive quantity moved. |
| unit_of_measure | VARCHAR2(30) | No | `nn_stock_movement_unit` | Stores the measurement unit for the movement. |
| moved_at | TIMESTAMP | No | `nn_stock_movement_moved_at` | Stores when the movement occurred. |
| recorded_by_user_id | NUMBER(10) | No | `nn_stock_movement_recorded_by_user_id`, `fk_stock_movement_recorded_by_user` | Identifies the user responsible for recording the event. |
| receipt_detail_id | NUMBER(10) | Yes | `fk_stock_movement_receipt_detail` | Optionally identifies the receipt line that originated the movement. |
| reference_note | VARCHAR2(1000) | Yes | — | Stores an optional movement explanation or reference. |

The movement-location rule is enforced by `ck_stock_movement_locations`:

- A `RECEIPT` has no source location and must have a destination.
- A `TRANSFER` must have both locations, and they must be different.
- An `ISSUE` must have a source location and no destination.
- An `ADJUSTMENT` must identify exactly one of the source or destination locations.

### 10.18 PHYSICAL_STOCK_COUNT

**Purpose:** Stores physical stock-count events performed by a cooperative.

**Normalization:** Count-level information is stored separately from individual crop/location measurements in `COUNT_DETAIL`.

**Primary key:** `count_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| count_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_physical_stock_count` | Uniquely identifies a physical count event. |
| cooperative_id | NUMBER(10) | No | `nn_count_cooperative_id`, `fk_physical_stock_count_cooperative` | Identifies the cooperative being counted. |
| count_number | VARCHAR2(30) | No | `nn_count_number` | Provides a count reference unique within the cooperative. |
| counted_at | TIMESTAMP | No | `nn_counted_at` | Stores the date and time of the physical count. |
| count_status | VARCHAR2(30) DEFAULT 'OPEN' | No | `ck_count_status` | Tracks the count workflow status. |
| created_by_user_id | NUMBER(10) | No | `nn_count_created_by_user_id`, `fk_physical_stock_count_created_by_user` | Identifies the user who initiated the count. |
| reviewed_by_user_id | NUMBER(10) | Yes | `fk_physical_stock_count_reviewed_by_user` | Records the optional user who reviewed the count. |

I enforce uniqueness on `(cooperative_id, count_number)` using `uq_physical_stock_count_number`.

### 10.19 COUNT_DETAIL

**Purpose:** Stores the physical quantity counted for a particular crop at a particular storage location.

**Normalization:** Each row represents one measurement within a count event. Count header information remains in `PHYSICAL_STOCK_COUNT`.

**Primary key:** `count_detail_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| count_detail_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_count_detail` | Uniquely identifies a physical count line. |
| count_id | NUMBER(10) | No | `nn_count_detail_count_id`, `fk_count_detail_physical_stock_count` | Links the line to its physical count event. |
| location_id | NUMBER(10) | No | `nn_count_detail_location_id`, `fk_count_detail_storage_location` | Identifies the storage location that was counted. |
| coop_crop_id | NUMBER(10) | No | `nn_count_detail_coop_crop_id`, `fk_count_detail_coop_crop` | Identifies the crop being counted. |
| counted_quantity | NUMBER(14,3) | No | `ck_count_detail_quantity` | Stores the actual physical quantity. Zero is permitted, but negative quantities are not. |
| unit_of_measure | VARCHAR2(30) | No | `nn_count_detail_unit` | Defines the measurement unit for the count. |

I enforce uniqueness on `(count_id, location_id, coop_crop_id)` using `uq_count_detail_line`. This prevents duplicate lines for the same crop and location in one count.

### 10.20 STOCK_RECONCILIATION

**Purpose:** Stores the comparison and investigation outcome for an individual physical count line.

**Normalization:** The count line remains in `COUNT_DETAIL`. I store the book-quantity snapshot and calculate the variance in a reporting view instead of storing a second copy of a derived value.

**Primary key:** `reconciliation_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| reconciliation_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_stock_reconciliation` | Uniquely identifies a reconciliation record. |
| count_detail_id | NUMBER(10) | No | `uq_stock_reconciliation_count_detail`, `fk_stock_reconciliation_count_detail` | Links to one count line and permits at most one reconciliation per line. |
| book_quantity_snapshot | NUMBER(14,3) | No | `ck_book_quantity_snapshot` | Stores the system-recorded stock quantity at count time. |
| discrepancy_status | VARCHAR2(30) | No | `ck_discrepancy_status` | Records whether the comparison found a discrepancy. |
| investigation_status | VARCHAR2(30) | No | `ck_investigation_status` | Records the status of the investigation process. |
| investigation_findings | VARCHAR2(1000) | Yes | — | Stores investigation details when a discrepancy requires review. |
| loss_confirmed | CHAR(1) | Yes | `ck_loss_confirmed` | Records whether an investigation confirmed an actual loss. NULL means the decision has not yet been made. |
| reviewed_by_user_id | NUMBER(10) | Yes | `fk_stock_reconciliation_reviewed_by_user` | Identifies the optional manager who reviewed the reconciliation. |
| reviewed_at | TIMESTAMP | Yes | `ck_reconciliation_review_pair` | Records the time of review. |

I calculate variance using:

`counted_quantity - book_quantity_snapshot`

The calculated value is exposed as `variance_quantity` in `vw_stock_reconciliation_detail`. It is not stored as another base-table column.

### 10.21 LOSS_RECORD

**Purpose:** Stores confirmed post-harvest or inventory losses established through investigation.

**Normalization:** Loss information is separated from the reconciliation record because a reconciliation can exist without proving an actual loss.

**Primary key:** `loss_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| loss_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_loss_record` | Uniquely identifies a confirmed loss. |
| reconciliation_id | NUMBER(10) | No | `nn_loss_reconciliation_id`, `fk_loss_record_stock_reconciliation` | Links the loss to the reconciliation that established it. |
| loss_quantity | NUMBER(14,3) | No | `ck_loss_record_quantity` | Stores the confirmed quantity lost; it must be positive. |
| unit_of_measure | VARCHAR2(30) | No | `nn_loss_record_unit` | Identifies the measurement unit of the loss. |
| loss_reason | VARCHAR2(150) | No | `nn_loss_record_reason` | Records the confirmed cause of the loss. |
| confirmed_at | TIMESTAMP | No | `nn_loss_record_confirmed_at` | Records when the loss was confirmed. |
| confirmed_by_user_id | NUMBER(10) | No | `nn_loss_record_confirmed_by_user_id`, `fk_loss_record_confirmed_by_user` | Identifies the user who confirmed the loss. |
| notes | VARCHAR2(1000) | Yes | — | Stores optional supporting information. |

### 10.22 AUDIT_LOG

**Purpose:** Stores important application events for accountability and traceability.

**Normalization:** Audit events are stored separately from business transactions so that the history of important actions can be recorded.

**Primary key:** `audit_id`.

| Column | Oracle data type | NULL allowed? | Constraint | Why / description |
|---|---|---|---|---|
| audit_id | NUMBER(10) GENERATED BY DEFAULT AS IDENTITY | No | `pk_audit_log` | Uniquely identifies an audit event. |
| user_id | NUMBER(10) | No | `nn_audit_log_user_id`, `fk_audit_log_system_user` | Identifies the user associated with the event. |
| event_type | VARCHAR2(30) | No | `ck_audit_event_type` | Identifies the action, such as CREATE, UPDATE or APPROVE. |
| entity_name | VARCHAR2(60) | No | `nn_audit_log_entity_name` | Identifies the affected database entity. |
| record_key | VARCHAR2(150) | No | `nn_audit_log_record_key` | Stores the key of the affected record as an audit reference. |
| event_at | TIMESTAMP DEFAULT SYSTIMESTAMP | No | `nn_audit_log_event_at` | Records when the event occurred. |
| old_value_summary | VARCHAR2(4000) | Yes | — | Stores an optional summary of the previous value. |
| new_value_summary | VARCHAR2(4000) | Yes | — | Stores an optional summary of the new value. |

---

## 11. Foreign-key referential actions

I choose a delete rule for every foreign key in the physical database.

Oracle supports `ON DELETE CASCADE` and `ON DELETE SET NULL`. Its default behaviour is NO ACTION. The `RESTRICT` keyword is not used in Oracle.

### 11.1 NISR survey/reference model

| Foreign-key constraint | Child table | Child columns | Parent table | Delete rule | Why I chose it |
|---|---|---|---|---|---|
| `fk_district_province` | DISTRICT | province_id | PROVINCE | NO ACTION | Historical province references must not disappear while districts depend on them. |
| `fk_survey_segment_district` | SURVEY_SEGMENT | district_id | DISTRICT | NO ACTION | A district must remain while survey segments refer to it. |
| `fk_survey_farmer_survey_segment` | SURVEY_FARMER | segment_id | SURVEY_SEGMENT | NO ACTION | Farmer identifiers depend on their original survey segment. |
| `fk_plot_survey_farmer` | PLOT | segment_id, farmer_local_id | SURVEY_FARMER | NO ACTION | A plot must retain its farmer and segment reference. |
| `fk_crop_category` | CROP | category_id | CROP_CATEGORY | NO ACTION | A crop category must remain while crop options use it. |
| `fk_plot_crop_observation_plot` | PLOT_CROP_OBSERVATION | segment_id, farmer_local_id, plot_no | PLOT | NO ACTION | Preserves plot history while production observations depend on it. |
| `fk_plot_crop_observation_crop` | PLOT_CROP_OBSERVATION | crop_id | CROP | NO ACTION | Prevents deletion of a crop option used by survey observations. |
| `fk_plot_crop_explanation_observation` | PLOT_CROP_EXPLANATION | source_observation_id | PLOT_CROP_OBSERVATION | ON DELETE CASCADE | Explanations have no independent meaning without their source observation. |

### 11.2 Cooperative operational model

| Foreign-key constraint | Child table | Child column(s) | Parent table | Delete rule | Why I chose it |
|---|---|---|---|---|---|
| `fk_cooperative_member_cooperative` | COOPERATIVE_MEMBER | cooperative_id | COOPERATIVE | NO ACTION | Protects cooperative records referenced by members. |
| `fk_system_user_cooperative` | SYSTEM_USER | cooperative_id | COOPERATIVE | NO ACTION | Preserves the cooperative context of system users. |
| `fk_coop_crop_cooperative` | COOP_CROP | cooperative_id | COOPERATIVE | NO ACTION | Keeps crop catalogue entries tied to their cooperative. |
| `fk_storage_location_cooperative` | STORAGE_LOCATION | cooperative_id | COOPERATIVE | NO ACTION | Protects storage-location history. |
| `fk_produce_receipt_cooperative` | PRODUCE_RECEIPT | cooperative_id | COOPERATIVE | NO ACTION | Receipt history must remain linked to its cooperative. |
| `fk_produce_receipt_cooperative_member` | PRODUCE_RECEIPT | member_id | COOPERATIVE_MEMBER | NO ACTION | Preserves the delivering member reference. |
| `fk_produce_receipt_system_user` | PRODUCE_RECEIPT | received_by_user_id | SYSTEM_USER | NO ACTION | Preserves the identity of the user who recorded the receipt. |
| `fk_receipt_detail_produce_receipt` | RECEIPT_DETAIL | receipt_id | PRODUCE_RECEIPT | ON DELETE CASCADE | A receipt detail cannot exist without its receipt header. |
| `fk_receipt_detail_coop_crop` | RECEIPT_DETAIL | coop_crop_id | COOP_CROP | NO ACTION | Preserves crop identity in receipt history. |
| `fk_stock_movement_coop_crop` | STOCK_MOVEMENT | coop_crop_id | COOP_CROP | NO ACTION | Preserves crop identity for every movement. |
| `fk_stock_movement_from_location` | STOCK_MOVEMENT | from_location_id | STORAGE_LOCATION | NO ACTION | Preserves source-location references in movement history. |
| `fk_stock_movement_to_location` | STOCK_MOVEMENT | to_location_id | STORAGE_LOCATION | NO ACTION | Preserves destination-location references in movement history. |
| `fk_stock_movement_recorded_by_user` | STOCK_MOVEMENT | recorded_by_user_id | SYSTEM_USER | NO ACTION | Preserves accountability for every stock movement. |
| `fk_stock_movement_receipt_detail` | STOCK_MOVEMENT | receipt_detail_id | RECEIPT_DETAIL | ON DELETE SET NULL | A movement remains in the stock ledger if its optional receipt-line reference is deleted. |
| `fk_physical_stock_count_cooperative` | PHYSICAL_STOCK_COUNT | cooperative_id | COOPERATIVE | NO ACTION | Protects the cooperative identity of count events. |
| `fk_physical_stock_count_created_by_user` | PHYSICAL_STOCK_COUNT | created_by_user_id | SYSTEM_USER | NO ACTION | Preserves the user attribution for count creation. |
| `fk_physical_stock_count_reviewed_by_user` | PHYSICAL_STOCK_COUNT | reviewed_by_user_id | SYSTEM_USER | ON DELETE SET NULL | The count remains valid if an optional reviewer account is removed. |
| `fk_count_detail_physical_stock_count` | COUNT_DETAIL | count_id | PHYSICAL_STOCK_COUNT | ON DELETE CASCADE | Count lines cannot exist without their count header. |
| `fk_count_detail_storage_location` | COUNT_DETAIL | location_id | STORAGE_LOCATION | NO ACTION | Preserves storage locations used in count history. |
| `fk_count_detail_coop_crop` | COUNT_DETAIL | coop_crop_id | COOP_CROP | NO ACTION | Preserves crop references used in count history. |
| `fk_stock_reconciliation_count_detail` | STOCK_RECONCILIATION | count_detail_id | COUNT_DETAIL | NO ACTION | Protects the source count evidence associated with a reconciliation. |
| `fk_stock_reconciliation_reviewed_by_user` | STOCK_RECONCILIATION | reviewed_by_user_id | SYSTEM_USER | ON DELETE SET NULL | Retains reconciliation history while allowing an optional reviewer reference to be cleared. |
| `fk_loss_record_stock_reconciliation` | LOSS_RECORD | reconciliation_id | STOCK_RECONCILIATION | NO ACTION | Protects evidence supporting a confirmed loss. |
| `fk_loss_record_confirmed_by_user` | LOSS_RECORD | confirmed_by_user_id | SYSTEM_USER | NO ACTION | Preserves the user attribution for a confirmed loss. |
| `fk_audit_log_system_user` | AUDIT_LOG | user_id | SYSTEM_USER | NO ACTION | Preserves the user reference associated with an audit event. |

### 11.3 Handling key updates in Oracle

Oracle does not support `ON UPDATE CASCADE`.

I therefore treat primary keys as immutable identifiers.

If a key correction is unavoidable, I use a controlled transaction to identify dependent rows, make the required changes in a planned order, validate all foreign-key relationships and commit only after the checks succeed.

I avoid changing generated identifiers or NISR source identifiers after insertion.

---

## 12. Additional UNIQUE and CHECK constraints

### 12.1 UNIQUE constraints

| Constraint name | Table | Column(s) | Why I use it |
|---|---|---|---|
| `uq_province_name` | PROVINCE | province_name | Prevents duplicate province names. |
| `uq_district_province_label` | DISTRICT | province_id, source_district_label | Prevents duplicate district labels within the same province. |
| `uq_crop_category_name` | CROP_CATEGORY | category_name | Prevents duplicate crop categories. |
| `uq_crop_source_name` | CROP | source_crop_name | Stores each NISR crop option once. |
| `uq_cooperative_code` | COOPERATIVE | cooperative_code | Prevents duplicate cooperative codes. |
| `uq_cooperative_member_code` | COOPERATIVE_MEMBER | cooperative_id, member_code | Ensures member codes are unique within a cooperative. |
| `uq_coop_crop_name` | COOP_CROP | cooperative_id, crop_name | Prevents duplicate crop names in one cooperative's catalogue. |
| `uq_storage_location_code` | STORAGE_LOCATION | cooperative_id, location_code | Prevents duplicate location codes within a cooperative. |
| `uq_produce_receipt_number` | PRODUCE_RECEIPT | cooperative_id, receipt_number | Prevents duplicate receipt numbers within a cooperative. |
| `uq_physical_stock_count_number` | PHYSICAL_STOCK_COUNT | cooperative_id, count_number | Prevents duplicate count references within a cooperative. |
| `uq_count_detail_line` | COUNT_DETAIL | count_id, location_id, coop_crop_id | Allows only one line for each crop/location/count combination. |
| `uq_stock_reconciliation_count_detail` | STOCK_RECONCILIATION | count_detail_id | Allows at most one reconciliation per count line. |

The uniqueness of `SYSTEM_USER.username` is enforced by a unique function-based index on `UPPER(username)`, so login names are unique regardless of letter case.

The Phase II candidate business key for `PLOT_CROP_OBSERVATION` will be checked during data validation. I do not use a simple UNIQUE constraint on a nullable crop-specification column because Oracle permits multiple NULL values in a unique key.

### 12.2 CHECK constraints

| Constraint name | Table | Rule | Why I use it |
|---|---|---|---|
| `ck_plot_area_sqm` | PLOT | `plot_area_sqm >= 0` | Prevents negative plot areas. |
| `ck_explanation_sequence_no` | PLOT_CROP_EXPLANATION | `sequence_no IN (1,2,3)` | Preserves the three original explanation positions. |
| `ck_cooperative_status` | COOPERATIVE | `status IN ('ACTIVE','INACTIVE')` | Restricts cooperative statuses. |
| `ck_member_status` | COOPERATIVE_MEMBER | `status IN ('ACTIVE','INACTIVE')` | Restricts membership statuses. |
| `ck_system_user_role` | SYSTEM_USER | `role IN ('RECEIVING','INVENTORY','MANAGEMENT')` | Restricts application roles. |
| `ck_system_user_active` | SYSTEM_USER | `is_active IN ('Y','N')` | Restricts active-account values. |
| `ck_coop_crop_active` | COOP_CROP | `is_active IN ('Y','N')` | Restricts active crop-catalogue values. |
| `ck_storage_location_active` | STORAGE_LOCATION | `is_active IN ('Y','N')` | Restricts active storage-location values. |
| `ck_storage_location_type` | STORAGE_LOCATION | `location_type IN ('WAREHOUSE','STORE','DRYING_AREA','OTHER')` | Restricts storage-facility types. |
| `ck_receipt_status` | PRODUCE_RECEIPT | `receipt_status IN ('DRAFT','ACCEPTED','REJECTED','POSTED')` | Restricts receipt workflow statuses. |
| `ck_receipt_detail_quantity` | RECEIPT_DETAIL | `accepted_quantity > 0` | Prevents zero or negative accepted quantities. |
| `ck_stock_movement_type` | STOCK_MOVEMENT | `movement_type IN ('RECEIPT','TRANSFER','ISSUE','ADJUSTMENT')` | Restricts movement types. |
| `ck_stock_movement_quantity` | STOCK_MOVEMENT | `quantity > 0` | Prevents zero or negative movement quantities. |
| `ck_stock_movement_locations` | STOCK_MOVEMENT | Type-dependent source/destination rule | Ensures the movement has the correct location combination. |
| `ck_count_status` | PHYSICAL_STOCK_COUNT | `count_status IN ('OPEN','SUBMITTED','REVIEWED','CLOSED')` | Restricts physical-count workflow statuses. |
| `ck_count_detail_quantity` | COUNT_DETAIL | `counted_quantity >= 0` | Allows zero stock but prevents negative physical quantities. |
| `ck_book_quantity_snapshot` | STOCK_RECONCILIATION | `book_quantity_snapshot >= 0` | Prevents negative recorded book quantities. |
| `ck_discrepancy_status` | STOCK_RECONCILIATION | `discrepancy_status IN ('NO_DISCREPANCY','DISCREPANCY_FOUND')` | Restricts reconciliation outcomes. |
| `ck_investigation_status` | STOCK_RECONCILIATION | `investigation_status IN ('NOT_REQUIRED','PENDING','INVESTIGATED','CLOSED')` | Restricts investigation workflow values. |
| `ck_loss_confirmed` | STOCK_RECONCILIATION | `loss_confirmed IN ('Y','N') OR loss_confirmed IS NULL` | Allows a pending decision while preventing invalid confirmation values. |
| `ck_reconciliation_review_pair` | STOCK_RECONCILIATION | Reviewer and review timestamp are both NULL or both supplied | Prevents incomplete reconciliation review records. |
| `ck_loss_record_quantity` | LOSS_RECORD | `loss_quantity > 0` | Requires a positive confirmed loss quantity. |
| `ck_audit_event_type` | AUDIT_LOG | `event_type IN ('CREATE','UPDATE','APPROVE','REVERSE','OTHER')` | Restricts audit event values. |

### 12.3 DEFAULT values

| Table | Column | Default | Reason |
|---|---|---|---|
| COOPERATIVE | status | `'ACTIVE'` | A newly registered cooperative starts as active. |
| COOPERATIVE_MEMBER | status | `'ACTIVE'` | A newly registered member starts as active. |
| SYSTEM_USER | is_active | `'Y'` | A new user account starts as active. |
| COOP_CROP | is_active | `'Y'` | A newly registered crop starts as active. |
| STORAGE_LOCATION | is_active | `'Y'` | A new storage location starts as active. |
| PRODUCE_RECEIPT | receipt_status | `'DRAFT'` | A new receipt starts as a draft. |
| PHYSICAL_STOCK_COUNT | count_status | `'OPEN'` | A new physical count starts as open. |
| AUDIT_LOG | event_at | `SYSTIMESTAMP` | Records the audit event time automatically if it is not supplied. |

All columns marked as mandatory in the physical data dictionary are created as `NOT NULL`. I use named not-null constraints following the `nn_<table>_<column>` convention where a separate NOT NULL constraint is required.

---

## 13. Index design

I create indexes to support foreign-key lookups, common joins, filters and reporting queries.

Primary-key and UNIQUE constraints create their own unique indexes. I avoid creating redundant indexes where an existing index already covers the leading columns of a foreign key.

All manually created indexes and constraint-supporting indexes are stored in `HARVEST_IDX`.

| Index name | Table | Indexed column(s) | Reason |
|---|---|---|---|
| `idx_survey_segment_district_id` | SURVEY_SEGMENT | district_id | Supports segment filtering by district. |
| `idx_crop_category_id` | CROP | category_id | Supports crop-category joins. |
| `idx_plot_crop_obs_plot_key` | PLOT_CROP_OBSERVATION | segment_id, farmer_local_id, plot_no | Supports the composite foreign key to PLOT. |
| `idx_plot_crop_obs_crop_id` | PLOT_CROP_OBSERVATION | crop_id | Supports crop-based survey analysis. |
| `idx_system_user_cooperative_id` | SYSTEM_USER | cooperative_id | Supports user lookup by cooperative. |
| `idx_system_user_username_upper` | SYSTEM_USER | `UPPER(username)` | Unique function-based index enforcing case-insensitive usernames. |
| `idx_produce_receipt_member_id` | PRODUCE_RECEIPT | member_id | Supports member receipt-history searches. |
| `idx_produce_receipt_received_by` | PRODUCE_RECEIPT | received_by_user_id | Supports receipt searches by receiving user. |
| `idx_receipt_detail_receipt_id` | RECEIPT_DETAIL | receipt_id | Supports receipt-line lookups. |
| `idx_receipt_detail_coop_crop_id` | RECEIPT_DETAIL | coop_crop_id | Supports crop-based receipt reporting. |
| `idx_stock_movement_crop_time` | STOCK_MOVEMENT | coop_crop_id, moved_at | Supports crop movement history and date-range reports. |
| `idx_stock_movement_from_location_id` | STOCK_MOVEMENT | from_location_id | Supports source-location movement lookups. |
| `idx_stock_movement_to_location_id` | STOCK_MOVEMENT | to_location_id | Supports destination-location movement lookups. |
| `idx_stock_movement_recorded_by` | STOCK_MOVEMENT | recorded_by_user_id | Supports user movement history. |
| `idx_stock_movement_receipt_detail` | STOCK_MOVEMENT | receipt_detail_id | Supports receipt-origin movement lookups. |
| `idx_physical_stock_count_created_by` | PHYSICAL_STOCK_COUNT | created_by_user_id | Supports count searches by creator. |
| `idx_physical_stock_count_reviewed_by` | PHYSICAL_STOCK_COUNT | reviewed_by_user_id | Supports count searches by reviewer. |
| `idx_count_detail_location_crop` | COUNT_DETAIL | location_id, coop_crop_id | Supports count lookup by location and crop. |
| `idx_count_detail_coop_crop_id` | COUNT_DETAIL | coop_crop_id | Supports crop-based count joins. |
| `idx_stock_reconciliation_reviewed_by` | STOCK_RECONCILIATION | reviewed_by_user_id | Supports reconciliation reviewer lookups. |
| `idx_loss_record_reconciliation_id` | LOSS_RECORD | reconciliation_id | Supports loss searches by reconciliation. |
| `idx_loss_record_confirmed_by` | LOSS_RECORD | confirmed_by_user_id | Supports loss-confirmation history. |
| `idx_loss_record_confirmed_at` | LOSS_RECORD | confirmed_at | Supports loss reporting by date. |
| `idx_audit_log_user_id` | AUDIT_LOG | user_id | Supports audit searches by user. |
| `idx_audit_log_event_at` | AUDIT_LOG | event_at | Supports time-based audit searches. |

The composite index `idx_stock_movement_crop_time` supports queries that search movement history by crop and time.

The unique function-based index `idx_system_user_username_upper` enforces case-insensitive username uniqueness. It also satisfies the requirement for a unique or function-based index.

The following foreign-key columns are already covered by leading columns of their primary-key or UNIQUE indexes, so I do not create redundant indexes for them:

- `DISTRICT.province_id`
- `SURVEY_FARMER.segment_id`
- `PLOT.segment_id, farmer_local_id`
- `PLOT_CROP_EXPLANATION.source_observation_id`
- `COOPERATIVE_MEMBER.cooperative_id`
- `COOP_CROP.cooperative_id`
- `STORAGE_LOCATION.cooperative_id`
- `PRODUCE_RECEIPT.cooperative_id`
- `PHYSICAL_STOCK_COUNT.cooperative_id`
- `RECEIPT_DETAIL` and `COUNT_DETAIL` relationships covered by their respective unique composite indexes.

---

## 14. Reporting views

I plan to create four reporting views.

| View name | Purpose | Main tables |
|---|---|---|
| `vw_receipt_detail_report` | Combines receipt information, cooperative, member, crop and receiving user into one readable report. | PRODUCE_RECEIPT, RECEIPT_DETAIL, COOPERATIVE, COOPERATIVE_MEMBER, COOP_CROP, SYSTEM_USER |
| `vw_daily_receipt_summary` | Summarizes accepted receipt quantities by date, cooperative and crop using GROUP BY. | PRODUCE_RECEIPT, RECEIPT_DETAIL, COOPERATIVE, COOP_CROP |
| `vw_loss_register_readonly` | Presents confirmed losses, reconciliation details, count lines, locations and confirming users. | LOSS_RECORD, STOCK_RECONCILIATION, COUNT_DETAIL, COOP_CROP, STORAGE_LOCATION, SYSTEM_USER |
| `vw_stock_reconciliation_detail` | Calculates physical-versus-book stock variance and presents investigation outcomes. | STOCK_RECONCILIATION, COUNT_DETAIL, COOP_CROP, STORAGE_LOCATION |

I create `vw_loss_register_readonly` using `WITH READ ONLY` because the loss register is intended for reporting and should not be edited through the view.

The reconciliation view calculates:

`variance_quantity = counted_quantity - book_quantity_snapshot`

A negative value indicates a shortage. A positive value indicates that physical stock exceeds the recorded quantity.

I query each view and capture its output as Phase IV evidence.

---

## 15. Staging-table design and data loading

### 15.1 Staging table

I use a staging table named:

`STG_NISR_SEASON_B_RAW`

The staging table contains the 98 original CSV columns as text using `VARCHAR2(4000)`.

I do not apply foreign keys, date conversions or numeric conversions during the initial import. This reduces the risk of rejecting a row because of an invalid value during the first load.

The staging table is a technical import table and is not one of the 22 business entities in my final ERD.

### 15.2 Data cleaning

I preserve the original NISR CSV and ZIP files unchanged.

I perform cleaning on staged data or on a separate working copy.

The cleaning process includes:

1. Trimming whitespace in selected fields, especially `s1q3` and `s2q4`.
2. Converting `s5q12` from `DD/MM/YYYY` text into Oracle DATE values.
3. Reviewing inconsistent farmer-type labels against the source metadata and questionnaire.
4. Investigating unusual coded category values before modifying them.
5. Preserving legitimate conditional blanks instead of replacing them with zero or "No".
6. Checking identifiers and duplicate values before loading normalized tables.
7. Preserving the farmer/segment relationships when using the pseudonymized farmer identifiers.

I record how many rows each cleaning operation affects.

### 15.3 Loading order

I load parent tables before child tables so that foreign-key relationships can be validated.

My NISR loading order is:

1. `PROVINCE`
2. `DISTRICT`
3. `SURVEY_SEGMENT`
4. `SURVEY_FARMER`
5. `PLOT`
6. `CROP_CATEGORY`
7. `CROP`
8. `PLOT_CROP_OBSERVATION`
9. `PLOT_CROP_EXPLANATION`

My cooperative-operational loading order is:

1. `COOPERATIVE`
2. `COOPERATIVE_MEMBER`
3. `SYSTEM_USER`
4. `COOP_CROP`
5. `STORAGE_LOCATION`
6. `PRODUCE_RECEIPT`
7. `RECEIPT_DETAIL`
8. `STOCK_MOVEMENT`
9. `PHYSICAL_STOCK_COUNT`
10. `COUNT_DETAIL`
11. `STOCK_RECONCILIATION`
12. `LOSS_RECORD`
13. `AUDIT_LOG`

Operational demonstration records must be clearly labelled `SYNTHETIC_TEST_DATA`. They must never be presented as NISR observations.

---

## 16. Additional cross-table business rules

Some business rules involve more than one table and cannot be guaranteed by a simple single-column foreign key or CHECK constraint.

I will validate the following rules using controlled PL/SQL logic and tests:

1. The member and receiving user on a receipt must belong to the same cooperative as that receipt.
2. The crop and storage locations used in a stock movement must belong to the appropriate cooperative.
3. The crop and location on a count detail must belong to the cooperative being counted.
4. Stock movements must not reduce a location's available stock below zero.
5. A loss record can only be created when investigation confirms an actual loss.
6. Reconciliation decisions must be consistent with the count details and the recorded book quantity.

These checks will be implemented and verified through appropriate database logic in the subsequent PL/SQL phases. I do not treat them as automatically enforced by the listed foreign keys.

---

## 17. Data validation and testing plan

After loading the data, I validate the database using the following checks.

### 17.1 Table and row-count validation

I compare the staging record count with the source file count.

The NISR production CSV contains 35,584 source records.

The normalized target tables will have different row counts because:

- Parent/reference tables contain distinct values rather than one row per source observation.
- Each observation references existing farmer, plot and crop records.
- A source observation may create zero or more explanation child records.

I therefore compare counts at the correct level:

- Source production records against `PLOT_CROP_OBSERVATION`.
- Distinct province values against `PROVINCE`.
- Distinct district/province combinations against `DISTRICT`.
- Distinct survey segments against `SURVEY_SEGMENT`.
- Distinct farmer/segment combinations against `SURVEY_FARMER`.
- Distinct plot keys against `PLOT`.
- Distinct crop categories against `CROP_CATEGORY`.
- Distinct crop options against `CROP`.
- Nonblank explanation values against `PLOT_CROP_EXPLANATION`.

I explain differences caused by normalization, cleaning or child-table expansion.

### 17.2 Referential-integrity validation

I check that:

- Every district has a valid province.
- Every survey segment has a valid district.
- Every farmer has a valid survey segment.
- Every plot has a valid farmer.
- Every crop option has a valid crop category.
- Every observation has a valid plot and crop.
- Every explanation has a valid parent observation.
- Every operational child record has its required parent.

I also validate the cross-table cooperative consistency rules described in Section 16.

### 17.3 Constraint testing

I test that the database correctly rejects:

- Duplicate primary-key values.
- Foreign-key values that do not exist in the parent table.
- NULL values in mandatory columns.
- Duplicate values in unique columns or combinations.
- Values that violate CHECK constraints.

For each test, I record the SQL statement and Oracle error message.

### 17.4 Referential-action testing

I demonstrate the required delete-rule behaviours using controlled test records.

| Rule | Expected result |
|---|---|
| ON DELETE CASCADE | Dependent child records are deleted with the parent. |
| ON DELETE SET NULL | The child record remains, but its optional foreign key becomes NULL. |
| NO ACTION | The parent deletion is rejected while a child reference exists. |

I perform these tests using controlled testing records, not by deleting the real NISR survey records.

### 17.5 Constraint-status validation

I verify that all project constraints are ENABLED and VALIDATED.

I check their names, constraint types, owning tables, status and validation status using the Oracle data dictionary.

### 17.6 Query validation

I test the database with:

- INNER JOIN and LEFT JOIN queries.
- GROUP BY and aggregate calculations.
- Subqueries.
- Queries against all reporting views.
- Execution-plan comparisons before and after creating a relevant index.

The Phase IV requirement for main tables to contain 100–500 or more rows is demonstrated using the real NISR observations where appropriate. Synthetic cooperative test records are labelled separately.

---

## 18. Final Phase IV implementation checklist

| Requirement | Implementation evidence |
|---|---|
| Final crow's-foot ERD | Updated ERD showing all entities, PK, FK, UQ, CK, cardinality, optionality and delete rules. |
| Editable ERD source | Original editable diagram file. |
| Oracle data dictionary | Table purpose, normalization, data types, sizes, NULL decisions, constraints and explanations. |
| Table creation | `database/ddl/01_create_tables.sql` |
| Constraints | `database/ddl/02_constraints.sql` |
| Indexes | `database/ddl/03_indexes.sql` |
| Views | `database/ddl/04_views.sql` |
| Staging load | `database/dml/05_staging_load.sql` |
| Data cleaning | `database/dml/06_clean.sql` |
| Loading normalized tables | `database/dml/07_load_tables.sql` |
| Constraint tests | `database/tests/08_constraint_tests.sql` |
| Referential-action tests | `database/tests/09_cascade_tests.sql` |
| Validation | `database/tests/10_validation.sql` |
| SQL queries | Join, GROUP BY, subquery and view tests in `queries/`. |
| Screenshots | Evidence of successful execution and test results showing my PDB name. |

**Implementation status:** This document defines my proposed Phase IV Oracle physical design and testing plan. I do not claim that the tables, constraints, indexes, views, staging import or validation tests have already been executed. Each implementation task is marked complete only after successful execution and verification.