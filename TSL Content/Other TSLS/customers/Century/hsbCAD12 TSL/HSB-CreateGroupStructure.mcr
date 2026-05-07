#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
PropString sHouse(0, T("House level"), T("House level"));
PropString sFloor1(1, T("Floor level 1"), T("Floor level 1"));
PropString sPlan1(2, T("Plan info"), T("Plan info"));
PropString sElev1(3, T("Elev info"), T("Elev info"));
PropString sSection1(4, T("Section info"), T("Section info"));
PropString sFloor2(5, T("Floor level 2"), T("Floor level 2"));
PropString sPlan2(6, T("Plan info"), T("Plan info"));
PropString sElev2(7, T("Elev info"), T("Elev info"));
PropString sSection2(8, T("Section info"), T("Section info"));
PropString sFloor3(9, T("Floor level 3"), T("Floor level 3"));
PropString sPlan3(10, T("Plan info"), T("Plan info"));
PropString sElev3(11, T("Elev info"), T("Elev info"));
PropString sSection3(12, T("Section info"), T("Section info"));

if( _bOnInsert ){
	if( insertCycleCount() > 1){
		return;
	}
	showDialog();
}

Group grPlan1(sHouse, sFloor1, sPlan1);
grPlan1.dbCreate();
Group grElev1(sHouse, sFloor1, sElev1);
grElev1.dbCreate();
Group grSection1(sHouse, sFloor1, sSection1);
grSection1.dbCreate();
Group grPlan2(sHouse, sFloor2, sPlan2);
grPlan2.dbCreate();
Group grElev2(sHouse, sFloor2, sElev2);
grElev2.dbCreate();
Group grSection2(sHouse, sFloor2, sSection2);
grSection2.dbCreate();
Group grPlan3(sHouse, sFloor3, sPlan3);
grPlan3.dbCreate();
Group grElev3(sHouse, sFloor3, sElev3);
grElev3.dbCreate();
Group grSection3(sHouse, sFloor3, sSection3);
grSection3.dbCreate();

eraseInstance();

#End
#BeginThumbnail


#End
