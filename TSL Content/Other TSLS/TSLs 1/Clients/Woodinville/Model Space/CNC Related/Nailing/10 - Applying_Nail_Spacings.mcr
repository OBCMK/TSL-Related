#Version 7
#BeginDescription
mk:16:5:05:changed 1/8 inch down for nailing lines on hsbid 32 beams 
kr: 16 May 05: Added move 1/8 inch up for nailing lines on some hsbid beams
mk:27-8-04: Nailing Spacings can be changed by using this tsl. You can enter the Spacing in the Prop dialog box, before applying.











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
double dMoveDist = Unit("1/8","inch");

Unit(1,"mm"); // the rest of script is in mm

PropDouble All(1,U(150),T("All Other Beams"));
PropDouble BP(2,U(150),T("Bottom Plate"));
PropDouble TP(3,U(150),T("Top Plate"));
PropDouble HDR(4,U(150),T("Header"));
PropDouble Jack(5,U(150),T("Jack"));
PropDouble Sill(6,U(150),T("Sill"));
PropDouble HDRC(7,U(150),T("HDR Cripple"));
PropDouble HDRS(8,U(150),T("HDR Sill"));
PropDouble SILLC(9,U(150),T("Sill Cripple"));
PropDouble BLOCKING(10,U(150),T("Blocking"));
PropDouble StudL(11,U(150),T("Studs on Left End of Panel"));
PropDouble StudR(12,U(150),T("Studs on Right End of Panel"));
PropDouble Stud(13,U(150),T("Studs"));
PropDouble KingStud(14,U(150),T("King Studs"));
PropDouble dbEdge(15,U(75),T("Distance Edge"));
PropDouble dbNE(16,U(75),T("Nailing Edge"));




String arHsbId[0];
double arSpacing[0];
if (_bOnInsert)
 {

String arYN[]={T("Yes"),T("No")};
PropString pMove(0,arYN,T("Move nailing lines"));
showDialog();
int bMove = (pMove==T("Yes"));

//  default spacing
arHsbId.append(""); arSpacing.append(All);  
arHsbId.append("32"); arSpacing.append(BP);//BOTTOM PLATE
arHsbId.append("4"); arSpacing.append(TP);//TOP PLATE
arHsbId.append("71"); arSpacing.append(HDR);//HEADER
arHsbId.append("78"); arSpacing.append(HDR);//HEADER
arHsbId.append("77"); arSpacing.append(HDR);//HEADER
arHsbId.append("18"); arSpacing.append(StudL);//END OF PANEL SIDE 1
arHsbId.append("24"); arSpacing.append(StudR);//END OF PANEL SIDE 2
arHsbId.append("114"); arSpacing.append(Stud);//STUDS IN PANEL
arHsbId.append("3"); arSpacing.append(TP);//TOP PLATE ANGLED WALL SIDE1
arHsbId.append("5"); arSpacing.append(TP);//TOP PLATE ANGLED WALL SIDE 2
arHsbId.append("94"); arSpacing.append(Sill);//SILL
arHsbId.append("83"); arSpacing.append(HDRS);//HDR SILL
arHsbId.append("86"); arSpacing.append(HDRS);//HDR SILL
arHsbId.append("73"); arSpacing.append(Jack);//JACK
arHsbId.append("74"); arSpacing.append(Jack);//JACK
arHsbId.append("75"); arSpacing.append(Jack);//JACK
arHsbId.append("76"); arSpacing.append(Jack);//JACK
arHsbId.append("79"); arSpacing.append(Jack);//JACK
arHsbId.append("80"); arSpacing.append(Jack);//JACK
arHsbId.append("95"); arSpacing.append(SILLC);//SILL CRIPPLE
arHsbId.append("96"); arSpacing.append(SILLC);//SILL CRIPPLE
arHsbId.append("99"); arSpacing.append(SILLC);//SILL CRIPPLE
arHsbId.append("130"); arSpacing.append(Jack);//JACK
arHsbId.append("105"); arSpacing.append(HDRC);//HDR CRIPPLE
arHsbId.append("214"); arSpacing.append(HDRC);//HDR CRIPPLE
arHsbId.append("84"); arSpacing.append(HDRC);//HDR CRIPPLE
arHsbId.append("88"); arSpacing.append(HDRC);//HDR CRIPPLE
arHsbId.append("90"); arSpacing.append(HDRC);//HDR CRIPPLE
arHsbId.append("66"); arSpacing.append(HDRC);//HDR CRIPPLE
arHsbId.append("67"); arSpacing.append(HDRC);//HDR CRIPPLE
arHsbId.append("68"); arSpacing.append(HDRC);//HDR CRIPPLE
arHsbId.append("69"); arSpacing.append(HDRC);//HDR CRIPPLE
arHsbId.append("81"); arSpacing.append(KingStud);//KING STUD
arHsbId.append("82"); arSpacing.append(KingStud);//KING STUD
arHsbId.append("131"); arSpacing.append(KingStud);//KING STUD
arHsbId.append("133"); arSpacing.append(KingStud);//KING STUD
arHsbId.append("412"); arSpacing.append(BLOCKING);//Blocking Up
arHsbId.append("12"); arSpacing.append(BLOCKING);//BLOCKING
arHsbId.append("2023"); arSpacing.append(BLOCKING);//BLOCKING
arHsbId.append("112211"); arSpacing.append(BLOCKING);//BLOCKING
arHsbId.append("93"); arSpacing.append(HDRC);//1/2 filler


	PrEntity ssE("\nSelect a set of elements",Element());
  	if (ssE.go()) { 
		Entity ents[0];
    		ents = ssE.set(); 
    		for (int i=0; i<ents.length(); i++) {
			 Element el = (Element)ents[i]; 
			 _Element.append(el); 
		}
	}

	for (int iElement=0;iElement<_Element.length();iElement++){
  		Element el  = _Element[iElement];
  		CoordSys csEl = el.zone(1).coordSys();
  		Plane planeBeam(csEl.ptOrg(),csEl.vecZ());
  		Beam arBeam[] = el.beam();
		Sheet arSheet[] = el.sheet();
  		NailLine arNl[] = el.nailLine(); 
  		for (int i=0; i<arNl.length(); i++) {
			Beam BmNailed[] = arNl[i].filterGenBeamsBeingNailed(arBeam,planeBeam,1000);
			if (BmNailed.length()>0){
										String hsbid = BmNailed[0].name("hsbid");


				if (bMove) { // PropString determines the value of bMove
					if (hsbid=="32") {
						Vector3d vecDir =  - dMoveDist  * csEl.vecY();  // scale the vector with distance to move
						arNl[i].transformBy(vecDir); 
					}
				}

        									double dbSpacing = arSpacing[ arHsbId.find(hsbid,0) ];
 										arNl[i].setSpacing(dbSpacing );
										if (hsbid== "2023") {
										arNl[i].dbErase();
															}
										if (hsbid== "112211") {
										arNl[i].dbErase();
															}
										if (hsbid== "412") {
										arNl[i].dbErase();
															}
										if (hsbid== "413") {
										arNl[i].dbErase();
															}
										if (hsbid== "78001") {
										arNl[i].dbErase();
															}
										if (hsbid== "93") {
										arNl[i].dbErase();
															}
										if (hsbid== "78008") {
										arNl[i].dbErase();
															}

										}	
		NailLine arNlEdge[]= NailLine().filterNailLinesCloseToSheetingEdge(arNl,arSheet,dbEdge);
  		for (int i=0; i<arNlEdge.length(); i++) {
 		arNlEdge[i].setSpacing(dbNE);
		}
	}
  }
  eraseInstance();
  return;
}

	












#End
#BeginThumbnail












#End
