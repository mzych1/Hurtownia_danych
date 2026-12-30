options obs=100; /* cap input rows for the captured run */

/* The feeding module imports the daily xlsx files and spisProduktow.xlsx
   before this point; small tables with the same columns stand in for the
   imported results, so the validation and archiving steps below run as written */
libname Lab6 ".";

data Lab6.content;
	length Data $8 Sklep_id $2 file $256;
	input Data $ godzina Sklep_id $ produkt_id ilosc file $;
	datalines;
20151001 28800 1 101 5 20151001s1.xlsx
20151001 50400 1 102 3 20151001s1.xlsx
20151001 36000 1 103 7 20151001s1.xlsx
20151002 30000 2 101 4 20151002s2.xlsx
20151002 55000 2 102 0 20151002s2.xlsx
20151003 43000 1 103 1 20151003s1.xlsx
20151003 70000 1 101 8 20151003s1.xlsx
;
run;

data Lab6.produkty;
	input id nazwa $;
	datalines;
101 chleb
102 mleko
103 maslo
;
run;

data Lab6.files;
	length fileName $256 fullDirectory $256;
	input fileName $ fullDirectory $;
	alreadyArchived = 0;
	successfullyRead = 0;
	blad_data = 0;
	blad_produkt_id = 0;
	blad_ilosc = 0;
	blad_id_sklepu = 0;
	datalines;
20151001s1.xlsx dane/20151001s1.xlsx
20151002s2.xlsx dane/20151002s2.xlsx
20151003s1.xlsx dane/20151003s1.xlsx
;
run;

data Lab6.archivedFiles;
	length fileName $256 fullDirectory $256;
	input fileName $ fullDirectory $;
	isArchived = 2;
	fileName = cats('"', fileName);
	fileName = cats(fileName, '"');
	fullDirectory = cats('"', fullDirectory, '"');
	datalines;
20151001s1.xlsx dane/20151001s1.xlsx
20151002s2.xlsx dane/20151002s2.xlsx
20151003s1.xlsx dane/20151003s1.xlsx
;
run;

/* scratch table that the module deletes at the end of a real run */
data Lab6.wczytaneDane;
	set Lab6.content;
run;
