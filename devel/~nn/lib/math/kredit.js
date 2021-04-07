function Calculate()
{
    cr_time = parseInt(document.f.cr_time.value);           // месяцев
    credit_sum = parseFloat(document.f.credit_sum.value);   // сумма кредита
    procent = parseFloat(document.f.procent.value);         // процентная ставка
    if ( !isNaN(credit_sum) )
    {
        if ( credit_sum > 0 )
        {
            if ( ( !isNaN(procent) ) && ( !isNaN(cr_time) ) )
            {
                i = procent / 1200;
                n = cr_time - 1;
                zn = 1;
                for ( j = 0; j < n; j++ )
                {
                    zn = zn * ( 1 + i );
                }
                zn = 1 / zn;
                zn = 1 - zn;
                month_pay = credit_sum * i / zn;
                min_rest = month_pay * 2.5;

                month_pay = Math.round(month_pay);
                min_rest = Math.round(min_rest);

                document.f.month_pay.value = month_pay;
                document.f.min_rest.value = min_rest;
            }
        }
    }
}