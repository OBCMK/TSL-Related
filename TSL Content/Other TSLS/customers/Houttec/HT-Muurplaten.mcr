#Version 7
#BeginDescription
OMSCHRIJVING
---------------------------
Deze tsl zal de muurplaten van een kap per dakvlak samenvoegen om ze vervolgens op handelslengte te splitsen. De voorkeurslengte zal als property in te geven zijn. 
Naast een voorkeurslengte zal er ook een minimale lengte op te geven zijn. Als de restmaat kleiner is dan de minimale lengte zal de laatste split niet op voorkeurslengte zijn maar op de minimale lengte.

Voorbeeld:
Een balk van 11500 mm
Voorkeurslengte: 5400 mm
Minimale lengte: 2700 mm

Splitlocaties:
5400 en 8800 mm

Lengtes:
5400, 3400 en 2700 mm

Nadat de muurplaten op handelslengte zijn gemaakt worden ze aan de hoofdgroep toegekend, hierdoor komen ze in de hsbDBase op de loslever lijst te staan.

Ook zal deze tsl per gecombineerde muurplaat ankers gaan verdelen. De ankers aan het uiteinde zullen op een vaste afstand (in te stellen via een property) van de kop geplaatst worden. Tussen de ankers aan de uiteinden van de gecombineerde muurplaat zullen de ankers verdeeld worden. De afstand tussen de ankers zal niet over een via de properties in te stellen maximale h.o.h.-maat gaan. De ankers zien er grafisch hetzelfde uit. Ze zijn van elkaar te onderscheiden door een tekst . Het type anker is via de properties te kiezen. Als de ankers geplaatst zijn zullen ze via een grippoint te verplaatsen zijn.

PROPERTIES IN OPM
-------------------------------------
-	Type anker (pulldown met 5 types)

-	Maximale h.o.h-maat (standaard 1000 mm)
-	Afstand tot de kop van de muurplaat (standaard 150 mm)

-	Voorkeurs lengte (standaard 5400 mm)
-	Minimale lengte (standaard 2700 mm)












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 22.05.2007 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 24.08.2007 (v1.1)
* Change: Seperate distance to head of beam into distance to left head and distance to right head.
*
*/

String arSType[] = {"A", "B", "C", "D", "E"};
PropString sAnchorType(0, arSType, T("Type"),0);

PropDouble dCenterSpacingAnchors(0, U(1000), T("Maximale h.o.h. afstand ankers"));
PropDouble dDistanceToEdgeLeft(1, U(150), T("Afstand tot kop van de muurplaat, links"));
PropDouble dDistanceToEdgeRight(2, U(150), T("Afstand tot kop van de muurplaat, rechts"));

PropInt dNSplitL (0, U(5400), T("Standaard Splitlengte"));
PropInt dMSplitL (1, U(2700), T("Minimale Splitlengte"));

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

if(_Map.getString("Insert") != "TRUE") {return;}

//array for beams where F-Ankers should be applied on.
Beam arFBm[0];

Vector3d vx;
Vector3d vy;
Vector3d vz;
//Loop over all elements
for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	//Coordsys and vectors of this element
	CoordSys csEl = el.coordSys();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	if( e==0 ){
		vx = vxEl;
		vy = vyEl;
		vz = vzEl;
	}
	
	//beams from this element
	Beam arBm[] = el.beam();
		
	//Loop over all beams in this element.
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( arBm[i].beamCode() == "MP" ){
       arFBm.append(arBm[i]);
    }

		
	}
}  //end loop elements


//Join beams if possible.
//Extreme points of original beam
Point3d ptMinI;
Point3d ptMaxI;

//extreme points of beams to check.
Point3d ptMinJ;
Point3d ptMaxJ;

//Array of joined beams
Beam arBmJoined[0];



 //Loop over all beams with specific beamcode and join them if possible.
for(int i=0; i<arFBm.length(); i++){
  //conttinue if beam is invalid
   if( !arFBm[i].bIsValid() ) continue;
   int nJoin = FALSE;
   arBmJoined.append(arFBm[i]);
   arFBm[i] =  Beam();

   //ptMin and ptMax of beam I
   ptMinI = arBmJoined[arBmJoined.length() - 1].ptRef() + arBmJoined[arBmJoined.length() - 1].vecX() * arBmJoined[arBmJoined.length() - 1].dLMin();
   ptMaxI = arBmJoined[arBmJoined.length() - 1].ptRef() + arBmJoined[arBmJoined.length() - 1].vecX() * arBmJoined[arBmJoined.length() - 1].dLMax();
   for(int j=0; j<arFBm.length(); j++){
     //continue if beam is invalid
     if( !arFBm[j].bIsValid() ) continue;
     //check if beam i and j are on the same axis. If not --> continue.
     if( abs(arBmJoined[arBmJoined.length() - 1].vecY().dotProduct(arBmJoined[arBmJoined.length() - 1].ptCen() - arFBm[j].ptCen())) > U(0.5) ) continue;
     //ptMin and ptMax of beam J
     ptMinJ = arFBm[j].ptRef() + arFBm[j].vecX() * arFBm[j].dLMin();
     ptMaxJ = arFBm[j].ptRef() + arFBm[j].vecX() * arFBm[j].dLMax();
     //check if end-points of beams are close enough to each other. If so join beams
     if( abs(arBmJoined[arBmJoined.length() - 1].vecX().dotProduct(ptMaxI - ptMinJ)) <= U(100.5) ){
       nJoin = TRUE;
       ptMaxI = ptMaxJ;
     }
     else if( abs(arBmJoined[arBmJoined.length() - 1].vecX().dotProduct(ptMaxI - ptMaxJ)) <= U(100.5) ){
       nJoin = TRUE;
       ptMaxI = ptMinJ;
     }
     else if( abs(arBmJoined[arBmJoined.length() - 1].vecX().dotProduct(ptMinI - ptMinJ)) <= U(100.5) ){
       nJoin = TRUE;
       ptMinI = ptMaxJ;
     }
     else if( abs(arBmJoined[arBmJoined.length() - 1].vecX().dotProduct(ptMinI - ptMaxJ)) <= U(100.5) ){
       nJoin = TRUE;
       ptMinI = ptMinJ;
     }

     //Join beams   
     if(nJoin){
       //join beams.
       arBmJoined[arBmJoined.length() - 1].dbJoin(arFBm[j]);
       //loop over all beams again
       j = -1;
       nJoin = FALSE;
     }
   } 
 }

int iLngbeam;
double dBmL;

//Loop over all joined beams and get the longest joined beam
for(int i=0; i<arBmJoined.length(); i++){
    //setting first beamlength  
	if (i=0)
	{ 
		iLngbeam=0;
		dBmL= arBmJoined[i].dL();
	}
	//if next beam is longer , keep that one 
    if (dBmL < arBmJoined[i].dL())
	{
	iLngbeam=i;
	dBmL = arBmJoined[i].dL();
	}
}

//check if the beam isValid
if (iLngbeam < arBmJoined.length()) {

	dBmL = arBmJoined[iLngbeam].dL();
	
	//Insertion point of first anchor.
  	Point3d ptSt = arBmJoined[iLngbeam].ptRef() + arBmJoined[iLngbeam].vecX() * arBmJoined[iLngbeam].dLMin();
	if( arBmJoined[iLngbeam].vecX().dotProduct(vx) > 0 ){
		ptSt += arBmJoined[iLngbeam].vecX() * dDistanceToEdgeLeft;
	}
	else{
		ptSt += arBmJoined[iLngbeam].vecX() * dDistanceToEdgeRight;
	}
	
	// calculate the number of anchors
	int nNrOfAnchors = int(dBmL - (dDistanceToEdgeLeft + dDistanceToEdgeRight))/dCenterSpacingAnchors + 1;
	
	// calculate the distance between them
	double dBetweenAnchors = (dBmL - (dDistanceToEdgeLeft + dDistanceToEdgeRight))/nNrOfAnchors;
	
	//Place insertion points for anchors in an array.
  	Point3d arPtAnchor[0];
	
	//add first point
  	arPtAnchor.append(ptSt);

	//rest of points
 	for(int j=0; j<nNrOfAnchors; j++){
   	 arPtAnchor.append(arPtAnchor[arPtAnchor.length() -1] + arBmJoined[iLngbeam].vecX() * dBetweenAnchors);
	}

	//Element which arBmJoined belongs to.
  	Element lstElements[0];

  	//Beam to place anchors on.
 	Beam lstBeams[0];
	
	//properties
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
   
	Element elJoined = arBmJoined[iLngbeam].element();
	
	//assing beam to floorgroup
	arBmJoined[iLngbeam].assignToElementFloorGroup(elJoined,TRUE,0,'Z');

 	lstElements.append(elJoined);
	lstBeams.append(arBmJoined[iLngbeam]);
    lstPropString.append(sAnchorType);

	//made the y direction always to the inside of the roof
    Vector3d vYAnchor = arBmJoined[iLngbeam].vecX().crossProduct(_ZW);

	if( vYAnchor.dotProduct(elJoined.vecY()) < 0 ){
		vYAnchor = -vYAnchor;
	}   


    Vector3d vXAnchor= vYAnchor.crossProduct(_ZW);
	Map mapAnker;
	mapAnker.setVector3d("vy", vYAnchor);
   

  	//Add achors to the beams.
	for(int j=0; j<arPtAnchor.length();j++){
		Line ln(arPtAnchor[j],arBmJoined[iLngbeam].vecY());
		Point3d lstPoints[0];
		lstPoints.append(arPtAnchor[j]);
		TslInst tslFAnker;
		tslFAnker.dbCreate("HT-F anker", vXAnchor ,vYAnchor ,lstBeams, lstElements, lstPoints , lstPropInt, lstPropDouble,lstPropString,0, mapAnker ); // create new instance
	}

	//////---------------------- split the beams on stocklength
	
      //double dNSplitL = 5400;	//Ideal splitlength
     // double dMSplitL = 2700;	//Minimal splitlength
      
		
		//count of splits normal length
	   int nNrOfNmp = int((dBmL - 1) / dNSplitL);
		
	   double dbRest = dBmL - (nNrOfNmp *dNSplitL);
		Beam BmToSplit = arBmJoined[iLngbeam];
	   Beam BmNew;
	
		Point3d PtStart = BmToSplit.ptRef() + BmToSplit.vecX() * BmToSplit.dLMin(); //PtFrom.vis();
		Point3d PtFrom;
		Point3d PtTo;
		double done = 0;	//special for if is smaller then the minimal lenght
		
	   
		
		if (dbRest < dMSplitL)  //dbrest is smaller then minimal length
		{ 
			 nNrOfNmp--;
			if (nNrOfNmp<0) {nNrOfNmp=0;}
		}
		
		//Body bdBm = arBmJoined[iLngbeam].envelopeBody();
		//Point3d pPtStart = bdBm.ptCen() - arBmJoined[iLngbeam].vecX() * .5 * bdBm.lengthInDirection(arBmJoined[iLngbeam].vecX());
		
		
		for (int j=0; j<nNrOfNmp; j++)
		{
		 	PtTo = PtStart + (BmToSplit.vecX() * dNSplitL);
		   PtFrom = PtTo;
			BmNew = BmToSplit.dbSplit(PtFrom ,PtTo );
          			
			//BmNew is always the rest of the beam so thats the beam to split further
			BmToSplit=BmNew;
			
			//reportMessage("\tBmNew " + BmNew.dL());

			PtStart= PtTo;
			
		}
		if (BmToSplit.dL() > dNSplitL) 
		{
			//So we still have a beam longer then Minimum Lenght, so do the last splitsing.
			dbRest = dBmL - dMSplitL;
			PtTo = PtStart + (BmToSplit.vecX() * dbRest);
			PtFrom = PtTo;
			BmNew = BmToSplit.dbSplit(PtFrom ,PtTo );
          			

		}

}// end check of beam

else
{ 
	//reportWarning ("No Joined beam found");
	return;
}













#End
#BeginThumbnail













#End
