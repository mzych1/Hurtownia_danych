options obs=100; /* cap input rows for the captured run */

/* Lab6.dataStore is produced by the feeding module from the xlsx files;
   a few sample rows with the same columns stand in for it here */
libname Lab6 ".";
data Lab6.dataStore;
	input Data godzina Sklep_id produkt_id ilosc;
	datalines;
20151001 28800 1 101 5
20151001 50400 1 102 3
20151001 36000 2 101 7
20151001 61200 2 103 2
20151002 30000 1 102 4
20151002 55000 1 101 6
20151002 43000 3 103 1
20151002 70000 3 102 8
20151003 32000 2 101 9
20151003 47000 2 103 3
20151003 41000 3 102 2
20151003 66000 1 103 5
;
run;
