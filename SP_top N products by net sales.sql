CREATE DEFINER=`root`@`localhost` PROCEDURE `get_top_n _products by Net_sales`( 
in_fiscal_year int,
in_market varchar(45),
   in_top_n int
)
BEGIN
Select 
Product,
round(sum(net_sales)/1000000,2) as net_sales_mln
from net_sales
where fiscal_year=in_fiscal_year
group by product
order by net_sales_mln desc
limit in_top_n;
END