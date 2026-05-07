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

Unit(1,"mm");

String arUseId[]={"114"//,"10002","10003","103","105","128","80","88","89","99"
};
String arHSBid[0];
String arMinimiser[0];
String arSubLabel[0];


arHSBid.append("114");
arMinimiser.append("S");
arSubLabel.append("S");

arHSBid.append("114");
arMinimiser.append("S");
arSubLabel.append("");

arHSBid.append("117");
arMinimiser.append("S");
arSubLabel.append("");

arHSBid.append("10002");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("10003");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("102");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("105");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("128");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("130");
arMinimiser.append("J");
arSubLabel.append("");

arHSBid.append("131");
arMinimiser.append("K");
arSubLabel.append("");

arHSBid.append("133");
arMinimiser.append("K");
arSubLabel.append("");

arHSBid.append("138");
arMinimiser.append("K");
arSubLabel.append("");

arHSBid.append("139");
arMinimiser.append("K");
arSubLabel.append("");

arHSBid.append("81");
arMinimiser.append("K");
arSubLabel.append("");

arHSBid.append("82");
arMinimiser.append("K");
arSubLabel.append("");

arHSBid.append("79");
arMinimiser.append("J");
arSubLabel.append("");

arHSBid.append("80");
arMinimiser.append("J");
arSubLabel.append("");

arHSBid.append("88");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("89");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("90");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("95");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("96");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("97");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("98");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("99");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("84");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("85");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("214");
arMinimiser.append("K");
arSubLabel.append("");

arHSBid.append("18");
arMinimiser.append("S");
arSubLabel.append("");

arHSBid.append("24");
arMinimiser.append("S");
arSubLabel.append("");

arHSBid.append("25");
arMinimiser.append("S");
arSubLabel.append("");

arHSBid.append("30");
arMinimiser.append("S");
arSubLabel.append("");

arHSBid.append("31");
arMinimiser.append("S");
arSubLabel.append("");

arHSBid.append("78000");
arMinimiser.append("SS");
arSubLabel.append("");

arHSBid.append("26");
arMinimiser.append("K");
arSubLabel.append("");

arHSBid.append("73");
arMinimiser.append("J");
arSubLabel.append("");

arHSBid.append("74");
arMinimiser.append("J");
arSubLabel.append("");

arHSBid.append("66");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("67");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("68");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("69");
arMinimiser.append("C");
arSubLabel.append("");

arHSBid.append("75");
arMinimiser.append("K");
arSubLabel.append("");

arHSBid.append("76");
arMinimiser.append("K");
arSubLabel.append("");

arHSBid.append("94");
arMinimiser.append("");
arSubLabel.append("");

arHSBid.append("83");
arMinimiser.append("");
arSubLabel.append("");

arHSBid.append("77");
arMinimiser.append("");
arSubLabel.append("");

//Insert donde in script.
if(_bOnInsert){
  //Select an element
  _Element.append(getElement(T("Select an element")));
  //Return to drawing. _bOnInsert is set to FALSE
  return;
}

//Check if there are elements selected. If not erase instance and return to drawing.
if(_Element.length()==0){eraseInstance(); return;}

//Assign selected element to el.
Element el = _Element[0];
//Create coordsys.
CoordSys csEl = el.coordSys();

//Get all beams from this element.
Beam arBm[] = el.beam();
for(int i=0; i<arBm.length(); i++){
  Beam bm =arBm[i];
  if(bm.type() == _kSFTopPlate){
    Point3d pp = bm.ptCen();pp.vis(1);
    Vector3d vecSort = -el.vecX();vecSort.vis(_Pt0,5);
    Beam arBmPerpSort[] = vecSort.filterBeamsPerpendicularSort(arBm);
    Beam studFirst = arBmPerpSort[1];
    Vector3d vecStartPoint = el.vecX();//arBm[i].vecX();
    studFirst.setColor(1);
    Point3d ptSf1 = studFirst.ptCen() - 0.5 * studFirst.vecY() * studFirst.dW();ptSf1.vis(5);
    double dUp = studFirst.vecX().dotProduct(studFirst.ptCen()-pp);
    Point3d ptS1 = ptSf1-dUp*studFirst.vecX();ptS1.vis(4);  Point3d ptTextend = ptS1+U(250)*vecSort;ptTextend.vis(6);
    Mark mrk (ptS1,vecStartPoint,"=>");//Mark mrk (ptS1,ptTextend,vecStartPoint,">Start Here");
    mrk.setTextPosition(0,-1,1);
    arBm[i].addTool(mrk);
    Mark mkr2 (ptSf1,vecStartPoint);
    arBm[i].addTool(mkr2);
    bm.addTool(mrk);
  //  studFirst.addTool(mrk);
  }
  Point3d ptText = arBm[i].ptCen() + 0.5 * arBm[i].vecX() * U(500);//+ U(15) * vecSort);//ptText.vis(1);
  Point3d ptTexte = arBm[i].ptCen() - 0.5 * arBm[i].vecX() * U(500);

  Beam arBmId[0];

  //On debug only
  //Display all beams of the element.
  if(_bOnDebug){
    Display dp(32);
    for(int i=0; i<arBm.length(); i++){
      dp.draw(arBm[i].realBody());
    }
  }
  String sNB=el.number();//Text;
  Vector3d vecNormalFaceT = arBm[i].vecX();
  Mark mrkT( ptTexte,ptText,vecNormalFaceT,sNB);
  mrkT.setTextPosition(_kCenter,_kCenter,1);
  arBm[i].addTool(mrkT);
  //filter the wanted HsbIds
  String strID = arBm[i].name("hsbId");
  if (arUseId.find(strID)==-1) {
    arBmId.append(arBm[i]);


    String strSubLabel = "";
    String strHSBid = arBm[i].hsbId();
    int foundID = arHSBid.find(strHSBid );
    if (foundID>-1){
		 strSubLabel=arSubLabel[foundID];
    }

    arBm[i].setSubLabel(strSubLabel);
    //Define points on both sides of the beam
    Point3d ptBm1 = arBm[i].ptCen() - 0.5 * arBm[i].vecY() * arBm[i].dW();
    Point3d ptBm2 = arBm[i].ptCen() + 0.5 * arBm[i].vecY() * arBm[i].dW();
    //Filter all beams with a T-connection on this beam. dRange is 0.
    Line lnBm1(ptBm1, arBm[i].vecX());// lnBm1.vis(3);//arBm[i].vecX());
    Line lnBm2(ptBm2, arBm[i].vecX());// lnBm2.vis(2);
    Beam arBmT[] = arBm[i].filterBeamsTConnection(arBm, 0.5 * arBm[i].dW(), TRUE);
  

    //get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
    String sCutAngle =arBm[i].strCutP() + ">";
    //filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
    String sAngle = sCutAngle.token(0,">");
    //Convert angle to double
    double dAngle = sAngle.atof();
    sAngle = abs(dAngle);

    if(abs(dAngle)>.001){
    	  Point3d ptMark= arBm[i].ptCen()+(0.5*arBm[i].dL())*arBm[i].vecX();//ptMark.vis(1);
  	    Vector3d vecNormalFace = arBm[i].vecX();
	
	    if (dAngle>0){
	 	    sAngle = "/"+sAngle;
      }
    else{
		  sAngle = "\\"+sAngle;
    }
    Mark mark1( ptMark, vecNormalFace,sAngle );
    mark1.setTextPosition(0,-1,0);
    arBm[i].addTool(mark1);
    }


    //get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
    String sCutAngleN =arBm[i].strCutN() + ">";
    //filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
    String sAngleN = sCutAngleN.token(0,">");
    //Convert angle to double
    double dAngleN = sAngleN.atof();
    sAngleN = abs(dAngleN);
    if(abs(dAngleN)>.001){
      Point3d ptMark= arBm[i].ptCen()+(-0.5*arBm[i].dL())*arBm[i].vecX();
      Vector3d vecNormalFace = arBm[i].vecY();
	
      if (dAngleN>0){
        sAngleN = "\\"+sAngleN;
      }
      else{
		    sAngleN = "/"+sAngleN;
      }
      Mark mark1( ptMark, vecNormalFace,sAngleN );
      mark1.setTextPosition(0,1,0);
      arBm[i].addTool(mark1);
    }  


    //Loop over all beams with a T-connection with male beam.
    for(int j=0; j<arBmT.length(); j++){
    
      //Eliminate head-to-head beams.
      if( arBmT[j].hasTConnection(arBm[i], 0.5 * arBm[i].dW(), TRUE) ) continue;
      //Vector in direction of centerpoint of male beam
      Vector3d vecNormalFace = arBmT[j].vecX();
      if( arBmT[j].vecY().dotProduct(arBm[i].ptCen() - arBmT[j].ptCen()) < 0 ){
        vecNormalFace = -arBmT[j].vecX();
      }
      //Point for plane to find intersection with lines.
      Point3d ptMarkPlane = arBmT[j].ptCen() + 0.5 * vecNormalFace * arBmT[j].dW();//ptMarkPlane.vis(7);
      //Define points on beam with a T-connection
      //Find intersection points with lines and a plane
      if (abs(lnBm1.vecX().dotProduct(arBmT[j].vecY()))<0.01) continue;
      if (abs(lnBm2.vecX().dotProduct(arBmT[j].vecY()))<0.01) continue;
      Point3d ptMark1 = lnBm1.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);//ptMark1.vis();
      Point3d ptMark2 = lnBm2.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);//ptMark2.vis();
      //Define a Mark-tool which draws two lines on the female beam of the T-connection.
      String strMark = arBm[i].hsbId();
      int foundID = arHSBid.find(strMark);
      if (foundID>-1){ 
	   	 strMark=arMinimiser[foundID];
      }

      Mark mark( ptMark1, ptMark2, vecNormalFace,strMark );
      //Add tool to the female beam of the T-connection.
      arBmT[j].addTool(mark);
    }
  }

   
}

//place marble on origin of element. (only shown if no display is used in tsl)
_Pt0 = el.ptOrg();

//change marble diameter
setMarbleDiameter(U(1));








#End
#BeginThumbnail

#End
