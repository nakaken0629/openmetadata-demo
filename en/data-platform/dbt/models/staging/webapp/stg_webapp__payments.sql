select
    id as payment_id,
    order_id,
    payment_method,
    -- Convert from cents to dollars
    amount / 100.0 as amount
from {{ source('webapp', 'payments') }}
