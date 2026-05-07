#Version 8
#BeginDescription
Version 1.3  07.07.2010   th@hsbCAD.de
- converts realBody of sheet
Version 1.2   08.11.2005   th@hsbCAD.de
   - bugFix Kompatibilität
Version 1.1   08.11.2005   th@hsbCAD.de
   - Abwärtskompatibilität zur Version hsbCAD 11 sicher gestellt
Version 1.0   03.11.2005   th@hsbCAD.de
   - konvertiert oder kopiert Platten in Stäbe
   - es wird nur die rechteckige Hüllform konvertiert

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArMode[] = {T("Erase Source Object"), T("Copy Object")};
	PropString sMode(0, sArMode, T("Mode"));

	
// on insert
	if (_bOnInsert){	
		Sheet sh[0];
		Vector3d vx;
		showDialog();	
		PrEntity ssE(T("Select a set of sheets"), Sheet());		
  		if (ssE.go()){
	 		Entity ents[0];
    		ents = ssE.set();
			for (int i = 0; i < ents.length(); i++) 
				sh.append((Sheet)ents[i]);

		}

			//sh = ssE.sheetSet();

		if (sMode == sArMode[1]){
			_Pt0 = getPoint(T("Select Base Point"));
			
			 while (_PtG.length() < 1) {
			   PrPoint ssP2(T("Select Insertion Point"),_Pt0); 
			   if (ssP2.go()==_kOk) 
      			_PtG.append( ssP2.value());
    		}
			
			//_PtG.append(getPoint(T("Select Insertion Point")));
			vx = _PtG[0] - _Pt0;
		}	

		for (int i = 0; i < sh.length() ; i++){
			Beam bm;
			//bm.dbCreate(sh[i].ptCen(), sh[i].vecX(),sh[i].vecY(),sh[i].vecZ(), sh[i].solidLength(), sh[i].solidWidth(), sh[i].dH(), 0,0,0);
			bm.dbCreate(sh[i].realBody(), sh[i].vecX(),sh[i].vecY(),sh[i].vecZ());
			bm.setColor(sh[i].color());
			bm.setMaterial(sh[i].material());			
			bm.setGrade(sh[i].grade());	
			String sTxt = 	sh[i].label();
			if ( sTxt.length() > 0 && sh[i].posnum()!= -1)
				sTxt = sTxt + "/" + 	sh[i].posnum();
			else if (sh[i].posnum()!= -1)
				sTxt = sh[i].posnum();					
			bm.setLabel(sTxt);				
			bm.setSubLabel(sh[i].subLabel());			
			bm.setInformation(sh[i].information());
			bm.setSubLabel2(sh[i].subLabel2());	
			//bm.assignToLayer(sh[i].layerName());
			if (sMode == sArMode[1])
				bm.transformBy(vx);
			else
				sh[i].dbErase();
		}
	eraseInstance();
  	return;
  	}


#End
#BeginThumbnail


#End
