"""
generate_seeds.py
-----------------
Generates realistic Quick Commerce seed CSVs for the DBT project.
Run once: python generate_seeds.py
"""
import csv, random
from datetime import datetime, timedelta

random.seed(42)

CITIES    = ['Mumbai', 'Bangalore', 'Delhi', 'Hyderabad', 'Chennai', 'Pune']
SEGMENTS  = ['Regular', 'Premium', 'New']
FIRST     = ['Arjun','Priya','Rahul','Sneha','Vikram','Ananya','Karthik','Divya','Rohan','Meera']
LAST      = ['Sharma','Kumar','Singh','Patel','Reddy','Nair','Mehta','Gupta','Joshi','Iyer']

# ── Customers ─────────────────────────────────────────────
customers = []
for i in range(1, 51):
    reg = datetime(2021,1,1) + timedelta(days=random.randint(0,900))
    customers.append({
        'customer_id': f'C{i:03d}',
        'first_name':  random.choice(FIRST),
        'last_name':   random.choice(LAST),
        'city':        random.choice(CITIES),
        'segment':     random.choices(SEGMENTS, weights=[60,20,20])[0],
        'registration_date': reg.strftime('%Y-%m-%d'),
        'email':       f'user{i}@example.com'
    })

# ── Products ──────────────────────────────────────────────
PRODUCTS = [
    ('Tata Salt 1kg','Grocery',28),('Amul Butter 500g','Dairy',270),
    ("Lay's Classic Chips",'Snacks',20),('Coca-Cola 2L','Beverages',95),
    ('Dove Soap Bar','Personal Care',55),('Basmati Rice 5kg','Grocery',450),
    ('Amul Milk 1L','Dairy',58),('Kurkure Masala','Snacks',20),
    ('Tropicana Orange 1L','Beverages',120),('Head Shoulders Shampoo','Personal Care',340),
    ('Maggi Noodles 12pk','Grocery',150),('Paneer 200g','Dairy',90),
    ('Haldiram Bhujia','Snacks',75),('Bisleri Water 5L','Beverages',55),
    ('Colgate Toothpaste','Personal Care',115),('Wheat Atta 10kg','Grocery',380),
    ('Amul Dahi 400g','Dairy',55),('Real Fruit Juice 1L','Beverages',130),
    ('Lays Baked','Snacks',20),('Vim Dishwash Liquid','Personal Care',180),
]
products = [{'product_id':f'P{i:03d}','product_name':n,'category':c,
             'price':p,'stock_qty':random.randint(50,500)}
            for i,(n,c,p) in enumerate(PRODUCTS,1)]

# ── Riders ────────────────────────────────────────────────
riders = [{'rider_id':f'R{i:02d}','rider_name':f'Rider {i}',
           'city':random.choice(CITIES),
           'rating':round(random.uniform(3.5,5.0),1),
           'is_active':random.choices(['true','false'],weights=[80,20])[0]}
          for i in range(1,16)]

# ── Orders ────────────────────────────────────────────────
STATUSES = ['delivered']*65 + ['cancelled']*20 + ['pending']*15
orders = []
for i in range(1,201):
    odate  = datetime(2022,1,1) + timedelta(days=random.randint(0,730))
    cust   = random.choice(customers)
    prod   = random.choice(products)
    rider  = random.choice(riders)
    qty    = random.randint(1,5)
    status = random.choice(STATUSES)
    dtime  = random.randint(12,85) if status=='delivered' else None
    orders.append({
        'order_id':          f'ORD{i:04d}',
        'customer_id':       cust['customer_id'],
        'product_id':        prod['product_id'],
        'rider_id':          rider['rider_id'],
        'order_date':        odate.strftime('%Y-%m-%d'),
        'order_hour':        random.randint(8,22),
        'status':            status,
        'quantity':          qty,
        'unit_price':        prod['price'],
        'total_amount':      round(prod['price']*qty,2),
        'delivery_time_mins':dtime,
        'city':              cust['city'],
    })

def write_csv(path, rows):
    with open(path,'w',newline='') as f:
        w = csv.DictWriter(f, fieldnames=rows[0].keys())
        w.writeheader(); w.writerows(rows)
    print(f'  Written → {path}  ({len(rows)} rows)')

print('\nGenerating seed CSV files...')
write_csv('seeds/raw_customers.csv', customers)
write_csv('seeds/raw_products.csv',  products)
write_csv('seeds/raw_riders.csv',    riders)
write_csv('seeds/raw_orders.csv',    orders)
print('Done!\n')
