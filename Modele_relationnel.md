# Modèle relationnel

- **Users**(<u>u_id</u>, username, birthdate, gender, orientation, city, country,
  email)

- **Descriptions**(<u>desc_id</u>, u_id, weight, height, eyes_ciolor, hair_color,
  hair_type, skin_type, corpulence, hobbies)

  - FK u_id -> Users(u_id)

- **Subscriptions**(<u>sub_id</u>, u_id, sub_type, sub_start, sub_end, sub_price,
  sub_advantage)

- **Places**(<u>pl_id</u>, pl_name, pl_address, pl_city, pl_coutry, pl_type,
  pl_capacity, pl_disponibility)

- **Events**(<u>ev_id</u>, ev_title, ev_description, ev_start, ev_end, ev_price,
  u_id, pl_id, ev_source)

  - FK u_id -> Users(u_id)
  - FK pl_id -> Places(pl_id)

- **Recommandations**(<u>rec_id</u>, u_id, rec_target_type, rec_target_id, rec_type,
  rec_score, rec_date, rec_reason)

  - FK u_id -> Users(u_id)

- **Interests**(<u>u_id, ev_id</u>, int_date)

  - PK (u_id, ev_id)
  - FK u_id -> Users(u_id)
  - FK ev_id -> Events(ev_id)

- **Participations**(<u>u_id, ev_id</u>, part_date)

  - PK (u_id, ev_id)
  - FK u_id -> Users(u_id)
  - FK ev_id -> Events(ev_id)

- **Interactions**(<u>int_id</u>, u_id_source, u_id_target, int_type, int_date,
  int_cancelled)

  - FK u_id_source -> Users(u_id)
  - FK u_id_target -> Users(u_id)

- **Social_Media**(<u>sm_id</u>, sm_name, sm_type)

- **Social_Profiles**(<u>sp_id</u>, u_id, sm_id, sp_username, sp_date, sp_url)

  - FK u_id -> Users(u_id)
  - FK sm_id -> Social_Media(sm_id)

- **Activities**(<u>act_id</u>, u_id, act_type, act_date, act_content, act_url)

  - FK u_id -> Users(u_id)

- **Tags**(<u>tag_id</u>, tag_name, tag_category, tag_subcategory)

- **User_Tags**(<u>u_id, tag_id</u>, ut_date)

  - PK (u_id, tag_id)
  - FK u_id -> Users(u_id)
  - FK tag_id -> Tags(tag_id)

- **Place_Tags**(<u>pl_id, tag_id</u>, pt_date)

  - PK (pl_id, tag_id)
  - FK pl_id -> Places(pl_id)
  - FK tag_id -> Tags(tag_id)

- **Event_Tags**(<u>ev_id, tag_id</u>, et_date)

  - PK (ev_id, tag_id)
  - FK ev_id -> Events(ev_id)
  - FK tag_id -> Tags(tag_id)

- **User_Matches**(<u>u_id1, u_id2</u>, match_date, match_status)

  - PK (u_id1, u_id2)
  - FK u_id1 -> Users(u_id)
  - FK u_id2 -> Users(u_id)
