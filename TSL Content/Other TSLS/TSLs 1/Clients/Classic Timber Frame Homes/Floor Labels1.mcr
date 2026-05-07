#Version 7
#BeginDescription
Place labels on the timbers based on the hsbID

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
//
// KR 2-9-04: added drawing of Cross code along beam axis
//


int nLunit = 4; // architectural (only used for beam length, others depend on hsb_settings)
int nPrec = 2;Unit(1,"inch"); // script uses inch
String arDir[]={"Horizontal","Vertical"};
PropString strDir(1,arDir,"Direction");

char cBS = '\\';
String strBS = cBS;

String arHsbId[]={"53335","53334","41147","41143"};
String arCross[]={   "P",    "B"           ,"FJ"        ,"FJ"};

//we could use this instead of the long strings above
//String arHsbId[0];
//String arCross[0];
//
//arHsbId.append("4101");arCross.append("U");
//
//arHsbId.append("41143");arCross.append("FJ");













if (_bOnInsert) {
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);

  return;

}

Display dp(3); // use color of entity for frame
dp.dimStyle("HSB-vp_Floor_label"); // dimstyle was adjusted for display in paper space, sets textHeight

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

		PLine Plcir; 
		Plcir.createCircle(ptM,bm.vecX(),dStr);

		Body bdBeam = bm.realBody();
		bdBeam.transformBy(csVp);
		//dp.draw(bdBeam);

		String Cross = arCross[iHsbId];
 	

			//////////////////////////////////////////////////////////////////////////////
			// KR: Here we define what to draw: text, offset, point
			Point3d ptT;
			int bDrawText = FALSE;
			String strT;
			int nOffsetX;
			int nOffsetY;
			if (Cross=="J") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "J";
				nOffsetX = -7;
				nOffsetY =0;
			}
			if (Cross=="D") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "D";
				nOffsetX = -7;
				nOffsetY =0;
			}
			if (Cross=="K") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "K";
				nOffsetX = -7;
				nOffsetY =0;
			}
			else if (Cross=="FJ") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "FJ";
				nOffsetX = -7;
				nOffsetY =0;
			}
			else if (Cross=="P") {
				ptT = pta;
				bDrawText = TRUE;
				strT = "P";
				nOffsetX = -1;
				nOffsetY =-2.5;
			}
			else if (Cross=="FJI") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "FJI";
				nOffsetX = 7;
				nOffsetY =0;
			}

			else if (Cross=="ST") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "S";
				nOffsetX = -7;
				nOffsetY =0;
			}
			else if (Cross=="B") {
				ptT = pta;
				bDrawText = TRUE;
				strT = "B";
				nOffsetX = -2;
				nOffsetY =-3;
			}
			else if (Cross=="LO") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "L";
				nOffsetX = -5;
				nOffsetY =0;
			}
	else if (Cross=="T") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "T";
				nOffsetX = -5;
				nOffsetY =0;
			}


			// now draw the text
			if (bDrawText) {
				Vector3d vecX = bm.vecX();
				vecX.transformBy(csVp);

vecX.normalize();
double DDOT = vecX.dotProduct(_XW);
if (DDOT < -0.05) vecX = -vecX;
else if (DDOT < 0.05) {
DDOT = vecX.dotProduct(_YW);
if (DDOT > 0) vecX = -vecX;
} 
				Vector3d vecY = _ZW.crossProduct(vecX);
				dp.draw(strT,ptT,vecX,vecY,nOffsetX,nOffsetY);
			}


	}
}
















#End
#BeginThumbnail

#End
