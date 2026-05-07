#Version 7
#BeginDescription
Blocking Down uses hsbID=12
Blocking UP uses hsbID=412

MK:13-8-04:show the height of the blocking piece on the elevation.
10/8/04:MK - this tsl will show the plan and section studs using different symbols. This is all based upon hsbID values.





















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


int nLunit = 2; // architectural (only used for beam length, others depend on hsb_settings)
int nPrec = 2;Unit(1,"mm"); // script uses inch
String arDir[]={"Horizontal","Vertical"};
PropString strDir(1,arDir,"Direction");


// symbols :  '/'  
//                   'O'   : letter O (not number zero)
//                   '\\'     need to have a double backslash
//                   'X'
//                   ' '      need blank (not empty otherwise TSL doesn't work)



String arHsbId[]={"413","12","2023"};
char arCross[]={'U','D','B','B'};


 if (strDir==arDir[1]) { // vertical
 	String arHsbIdVer[]={"32","4","83","78","12","86","94","71","114","3","5"};
	char arCrossVer[]={'X','X','X','X','/','X','X','X',' ',' ',' '};
	arHsbId=arHsbIdVer;
	arCross=arCrossVer;
 }


if (_bOnInsert) {
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);

  return;

}

Display dp(1); // use color of entity for frame
dp.dimStyle("HSB-bom1"); // dimstyle was adjusted for display in paper space, sets textHeight



// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;
	
/////////////////////////

Element el = vp.element();

CoordSys csVp = _Viewport[0].coordSys();



  Beam arBeam[0]; 
  arBeam  = el.beam();


for (int i=0; i<arBeam.length(); i++) {
    // loop over list items
    int bOK = false;
    Beam bm = arBeam[i];



    int iHsbId = arHsbId.find(bm.name("hsbId"));	

	if (iHsbId>-1){

		double dHL = bm.dL()/2;
		double dHH = bm.dH()/2;
		double dHW = bm.dW()/2;

    		Point3d ptM = bm.ptCen();
   		Point3d pta = bm.ptCen()+bm.vecX()*dHL+bm.vecY()*dHW+bm.vecZ()*dHH;
   		Point3d ptb = bm.ptCen()-bm.vecX()*dHL-bm.vecY()*dHW-bm.vecZ()*dHH;

   		Point3d ptc = bm.ptCen()+bm.vecX()*dHL-bm.vecY()*dHW+bm.vecZ()*dHH;
   		Point3d ptd = bm.ptCen()-bm.vecX()*dHL+bm.vecY()*dHW-bm.vecZ()*dHH;

double dBmLength = bm.solidLength();// - abs( bm.dW()*tan(dAngle) );
  // Convert to int.
  dBmLength = dBmLength + 0.5;
  dBmLength = (int)dBmLength;

Point3d test = bm.ptCen();
    test.transformBy(csVp);

            /////////////////////////////////////////////////////////////////////////

		pta.transformBy(csVp);
		ptb.transformBy(csVp);
		PLine L1(pta,ptb);

 		ptc.transformBy(csVp);
		ptd.transformBy(csVp);
		PLine L2(ptc,ptd);

		double dStr = dHW*.8;
		if (dHH<dHW){
			dStr = dHH*.8;
		}


	CoordSys cs = el.coordSys();

Point3d pt0 = cs.ptOrg();
Vector3d vec = ptM - pt0;
double dhg = _ZW.dotProduct(vec);
ptM.transformBy(csVp);
	PLine Plcir; Plcir.createCircle(ptM,bm.vecX(),dStr);

		Body bdBeam = bm.realBody();
		bdBeam.transformBy(csVp);
	//	dp.draw(bdBeam);

    		char Cross = arCross[iHsbId];
   	
    		if (Cross=='X') {
			dp.draw(L1);
			dp.draw(L2);
    		}	   	

   	
    		if (Cross=='/') {
			dp.draw(L1);
    		}	   	

   	
    		if (Cross=='\\') {
			dp.draw(L2);
    		}	   	


    		if (Cross=='O') {
			Plcir.transformBy(csVp);
			dp.draw(Plcir);
    		}	   

	if (Cross=='U') {
			//Plcir.transformBy(csVp);
			//dp.draw(Plcir);

String strU = "Up";
dp.draw(strU,pta,_XW,_YW,-1,0);

String strDHUP;
strDHUP.formatUnit(dhg,nLunit,nPrec); // convert the double to a string dp.draw(strDH,ptM,_XW,_YW,-0,0); // draw string

dp.draw(strDHUP,ptb,_XW,_YW,1,9);

   		}	 	
	if (Cross=='B') {
			//Plcir.transformBy(csVp);
			//dp.draw(Plcir);

//String strU = "Up";
//dp.draw(strU,pta,_XW,_YW,-1,0);

String strBL;
strBL.formatUnit(dhg,nLunit,nPrec); // convert the double to a string dp.draw(strDH,ptM,_XW,_YW,-0,0); // draw string

dp.draw(strBL,ptM,_XW,_YW,0,-3);

   		}	
	if (Cross=='D') {
			//Plcir.transformBy(csVp);
			//dp.draw(Plcir);

String strD = "Dn";
//dp.draw(strD,ptb,_XW,_YW,1,0);


//String strDH;
//strDH.formatUnit(dhg,nLunit,nPrec); // convert the double to a string dp.draw(strDH,ptM,_XW,_YW,-0,0); // draw string
//dp.draw(strDH,ptb,_XW,_YW,1,-2.5);
}

dp.draw("("+dBmLength+")",test,_XW,_YW,0,-2.5);


	}
}















#End
#BeginThumbnail


#End
