-- P2-01: the rest of scope section 11. New enum values need their own
-- migration: Postgres cannot use a value in the transaction that adds it.
alter type public.order_status add value 'preparing';
alter type public.order_status add value 'ready';
alter type public.order_status add value 'shipped';
alter type public.order_status add value 'out_for_delivery';
alter type public.order_status add value 'delivered';
alter type public.order_status add value 'completed';
alter type public.order_status add value 'delivery_failed';
alter type public.order_status add value 'refused';
alter type public.order_status add value 'returning';
alter type public.order_status add value 'returned';
