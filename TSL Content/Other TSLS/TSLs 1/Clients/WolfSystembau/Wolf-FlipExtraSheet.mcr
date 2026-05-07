#Version 7
#BeginDescription
Version 1.1   10.12.2007   th@hsbCAD.de
   - wechselt die Ausrichtung von Stirnplatten, wenn die in der Ansichtsrichtung des Elementes definiert ist
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	
// on insert
	if (_bOnInsert)
	{
		//showDialog();
		//_Pt0 = getPoint();		
		Sheet sh[0];
		PrEntity  ssE(T("|Select Sheets|"),Sheet());
		if (ssE.go())
			_Sheet.append(ssE.sheetSet());	

		return;
	}	
//end on insert________________________________________________________________________________		

// detect the sheet and convert it
	for (int i = 0; i < _Sheet.length();i++)
	{
		// get element coord sys
		Element el;
		el = _Sheet[i].element();
		
		
		if (el.bIsValid())
		{
			// midpoint of outline
			Point3d ptOl[] = el.plOutlineWall().vertexPoints(TRUE);
			Point3d ptMid;
			ptMid.setToAverage(ptOl);
			
			Vector3d  vx;
			vx = el.vecX();
			if (vx.dotProduct(_Sheet[i].ptCen()-ptMid)<0)
				vx *=-1;
			
			Body bd = _Sheet[i].envelopeBody();
			double dX;
			Point3d ptExtr[0];
			ptExtr = bd.extremeVertices(vx);
			dX = abs(vx.dotProduct(ptExtr[1]-ptExtr[0]));	
			
			// flip condition
			if (dX <= el.zone(_Sheet[i].myZoneIndex()).dH() && _Sheet[i].dH()>el.zone(_Sheet[i].myZoneIndex()).dH())
			{
				PlaneProfile pp = _Sheet[i].realBody().extractContactFaceInPlane(Plane(_Sheet[i].ptCen(), vx), U(100));
				pp.vis(1);
				Sheet sh;
				sh.dbCreate(pp,dX,0);
				sh.assignToLayer(_Sheet[i].layerName());
				sh.setMaterial(_Sheet[i].material());
				sh.setColor(_Sheet[i].color());
				_Sheet[i].dbErase();
			}
		}
	}
	eraseInstance();

#End
#BeginThumbnail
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
MR0HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*I^(/^15F_P"OZ#_T":KE
M5]7B^T>&;],[?(>*YSC.[#>7M_\`(N<_[/OQV9>TL3"_<#AJU/#_`/R$IO\`
MKQN__2>2LNM3PW\WB33X3_J[B=;>4?WHY/D<>V58C(Y&>*^OG\+)6YET4450
M@HHHH`****`"BBB@`HHHH`****`/(J***^>.X****`"BBB@`HHHH`****`"B
MBB@#Z9T.\_M7X=^$]1\ORO\`0/L?EYW?ZAC'NSQ][&<=NF34M9O@B6.?X0^&
MO*=9/(DNXIMASY;F8L%;T)4@X/8@UI5Y.)5JK.>?Q!1116)`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%,O59]`U=$!9VME(4#)(66-C^2@D^P)[4^I
M(_\`47O_`%XW/_HEZWPLN6O!^:&>=5=TB[CT_6K"]E#-';W$<KA!DD*P)Q[\
M52HK[5JZL9EB^M)-/U"YLI2K26\K1.4.02I(./;BJ]:GB7_D:M8_Z_IO_0S6
M72B[I,'N%%%%4`4444`%%%%`!1110`4444`>14445\\=P4444`%%%%`!1110
M`4444`%%%%`'O?PG_P"21W7_`&'7_P#1"5T=%%>7B_XAA4^(****YS,****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"K6FHLVHP02#,4[B&1?[R/\`*P]L
M@D4454':2:&MSS2BBBONS,U/$'_(2A_Z\;3_`-)XZRZ**F'PH;W"BBBJ$%%%
0%`!1110`4444`%%%%`'_V<U/
`

#End
