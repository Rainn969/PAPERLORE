# PAPERLORE ERD

```mermaid
erDiagram
    USERS ||--o{ ORDERS : places
    CATEGORIES ||--o{ BOOKS : groups
    ORDERS ||--|{ ORDER_ITEMS : contains
    BOOKS ||--o{ ORDER_ITEMS : appears_in
    USERS {
      int id PK
      varchar username UK
      varchar email UK
      varchar password
      enum role
    }
    CATEGORIES {
      int id PK
      varchar name UK
    }
    BOOKS {
      int id PK
      int category_id FK
      varchar title
      decimal price
      int stock
    }
    ORDERS {
      int id PK
      int user_id FK
      varchar order_code UK
      decimal total_amount
      enum status
    }
    ORDER_ITEMS {
      int id PK
      int order_id FK
      int book_id FK
      int quantity
      decimal price
      decimal subtotal
    }
```
