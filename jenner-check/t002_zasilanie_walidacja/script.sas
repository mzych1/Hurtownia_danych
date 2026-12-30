/* usuniecie ze zbioru content pustych obserwacji */
data Lab6.content;
	set Lab6.content;
	if Data = "." then delete;
	error = 0;
	existingProductId = 0;
run;

/* oznaczenie w zbiorze Lab6.content produktow ktorych id znajduje sie w zbiorze dostepnych produktow Lab6.produkty */
/* jesli id produktu istnieje to existingProductId=1, w p.p. existingProductId=0 */
data Lab6.produkty;
	set Lab6.produkty;
	call execute('
		proc sql;
			UPDATE Lab6.content tab  
   			SET existingProductId = 1
			where tab.produkt_id = '||id||';
		quit;
		');
run;

/* dodanie cudzyslowia dla zmiennej file w zbiorze Lab6.content */
data Lab6.content;
	set Lab6.content;
	file = cats('"', file);
	file = cats(file, '"');
run;

/* sprawdzanie poprawnosci wczytanych danych- zbior content, jesli dane sa bledne to wypisuje komunikat */
/* i oznaczam to w zmiennej error=1, gdy dane poprawne to error=0 */
data Lab6.content;
	set Lab6.content;
	
	/* data niezgodna z nazwa pliku */
	if Data NE  substr(file, 2, 8) then do;
		put 'BLAD (plik: ' file ') - data niezgodna z nazwa pliku: " ' Data '"';
		error = 1;
		call execute('
						proc sql;
						UPDATE Lab6.files t
   						SET blad_data = 1
 						where t.fileName = '||file||';
						quit;
			');
	end;
	
	/* nieistniejace id_produktu*/
	if existingProductId = 0 then do;
		put 'BLAD (plik: ' file ') - nieistniejace id produktu: " 'produkt_id'"';
		error = 1;
		call execute('
						proc sql;
						UPDATE Lab6.files t
   						SET blad_produkt_id = 1
 						where t.fileName = '||file||';
						quit;
			');
	end;
	
	/* niepoprawna (niedodatnia) ilosc */
	if ilosc < 1 then do;
		put 'BLAD (plik: ' file ') - niepoprawna (niedodatnia) ilosc: " 'Ilosc'"';
		error = 1;
		call execute('
						proc sql;
						UPDATE Lab6.files t
   						SET blad_ilosc = 1
 						where t.fileName = '||file||';
						quit;
			');
	end;
	
	/* podejrzanie duza ilosc */
	if ilosc > 1000000 then do;
		put 'BLAD (plik: ' file ') - podejrzanie duza ilosc: " 'Ilosc'"';
		error = 1;
		call execute('
						proc sql;
						UPDATE Lab6.files t
   						SET blad_ilosc = 1
 						where t.fileName = '||file||';
						quit;
			');
	end;
	
	/* id sklepu niezgodne z nazwa pliku */
	if Sklep_id NE  substr(file, 11, length(file)-16 ) then do;
		put 'BLAD (plik: ' file ') - id sklepu niezgodne z nazwa pliku: " 'Sklep_id'"';
		error = 1;
		call execute('
						proc sql;
						UPDATE Lab6.files t
   						SET blad_id_sklepu = 1
 						where t.fileName = '||file||';
						quit;
			');
	end;
run;

/* usuniecie cudzyslowia ze zmiennej file w zbiorze Lab6.content */
data Lab6.content;
	set Lab6.content;
	file = compress(file, '"');
run;

/* dodanie w zbiorze Lab6.archivedFiles zmiennej invalidData oraz filename2 - nazwa pliku bez znakow "" */
data Lab6.archivedFiles;
	set Lab6.archivedFiles;
	invalidData = 0;
	filename2 = compress(filename, '"');
run;

/* oznaczenie plikow czekajacych na archiwizacje ktore nie maja blednych danych przez invalidData=0, w p.p. invalidData > 0 */
data Lab6.archivedFiles;
	set Lab6.archivedFiles;
	if isArchived = 2 then do;
	call execute('
		proc sql;
			UPDATE Lab6.archivedFiles t
   			SET invalidData = (
								select count(*)
								from Lab6.content
								where file = '||fileName||' and error > 0
 					  			)
 			where t.fileName2 = '||fileName||';
		quit;
		');	
	end;
run;

/* usuwanie danych ktore sa w plikach z blednymi danymi */
data Lab6.archivedFiles;
	set Lab6.archivedFiles;
	if isArchived = 2 and invalidData > 0 then do;
	call execute('
		proc sql;
			delete from Lab6.content 
			where file = '||fileName||';
		quit;
		');	
	end;
run;


/* usuniecie ze zbioru Lab6.archivedFiles plikow w ktorych byly bledne dane i nie zostana one zarchiwizowane */
/* usuniecie znakow "" z fileName */
data Lab6.archivedFiles;
	set Lab6.archivedFiles;
	if invalidData > 0 then delete;
	fileName = compress(fileName, '"');
run;

/* usuniecie pomocniczych zmiennych ze zbiory Lab6.content */
data Lab6.content;
	set Lab6.content;
	drop file error existingProductId;
run;

/* dodanie danych z plikow bez bledow do pliku ze wszytkimi zarchiwizowanymi danymi */
proc append 
	base=Lab6.dataStore data=Lab6.content;
run;

/* wypisanie informacji o tym ktore pliki zostaly zarchiwizowane */	
data Lab6.archivedFiles;
	set Lab6.archivedFiles;
	if isArchived = 2 then do;
		put 'Zarchiwizowano plik ' fileName;
		call execute('
						proc sql;
						UPDATE Lab6.files t
   						SET successfullyRead = 1
 						where t.fullDirectory = '||fullDirectory||';
						quit;
			');
	end;
run;
		
/* usuniecie pomocniczych zmiennych ze zbioru Lab6.archivdFiles */
data Lab6.archivedFiles;
	set Lab6.archivedFiles;
	drop isArchived invalidData filename2;
run;

/* usuniecie pomocniczych zbiorow */
proc delete data = Lab6.content;
run;
proc delete data = Lab6.wczytaneDane;
run;