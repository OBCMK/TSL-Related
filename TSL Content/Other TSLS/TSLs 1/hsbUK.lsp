; Standard Commands

;**********************STEEL commands
(defun c:TS_WALL_CONNECTION_MASTER (/)
  (Hsb_ScriptInsert "TS_WALL_CONNECTION_MASTER" 0 "")
)
(defun c:TS_WALL_CONNECTION_CORNER (/)
  (Hsb_ScriptInsert "TS_WALL_CONNECTION_CORNER" 0 "")
)
(defun c:TS_WALL_CONNECTION_DBL_TEE (/)
  (Hsb_ScriptInsert "TS_WALL_CONNECTION_DBL_TEE" 0 "")
)
(defun c:TS_WALL_CONNECTION_TEE (/)
  (Hsb_ScriptInsert "TS_WALL_CONNECTION_TEE" 0 "")
)
(defun c:TS_WALL_GANG_STUDS (/)
  (Hsb_ScriptInsert "TS_WALL_GANG_STUDS" 0 "")
)
(defun c:TS_WALL_PROPS (/)
  (Hsb_ScriptInsert "TS_WALL_PROPS" 0 "")
)
(defun c:TS_WORKER_TRIGGER (/)
  (Hsb_ScriptInsert "TS_WORKER_TRIGGER" 0 "")
)
(defun c:TS_WALL_FRAMER (/)
  (Hsb_ScriptInsert "TS_WALL_FRAMER" 0 "")
)
(defun c:TS_PROJECT_DEFAULTS (/)
  (Hsb_ScriptInsert "TS_PROJECT_DEFAULTS" 0 "")
)
(defun c:TS_OPENING_EDITOR (/)
  (Hsb_ScriptInsert "TS_OPENING_EDITOR" 0 "")
)
(defun c:TS_OPENING_REMOVE_DATA (/)
  (Hsb_ScriptInsert "TS_OPENING_REMOVE_DATA" 0 "")
)
(defun c:TS_WORKER_TRIGGER (/)
  (Hsb_ScriptInsert "TS_WORKER_TRIGGER" 0 "")
)
(defun c:TS_WALL_SPLITS (/)
  (Hsb_ScriptInsert "TS_WALL_SPLITS" 0 "")
)
(defun c:TS_WALL_SPLICING (/)
  (Hsb_ScriptInsert "TS_WALL_SPLICING" 0 "")
)
(defun c:TS_INVENTORY_EDIT (/)
  (Hsb_ScriptInsert "TS_INVENTORY_EDIT" 0 "")
)
(defun c:GE_WALL_FLIP_CORNER (/)
  (Hsb_ScriptInsert "GE_WALL_FLIP_CORNER" 0 "")
)
(defun c:GE_WALL_FLIP_CORNER_GEN (/)
  (Hsb_ScriptInsert "GE_WALL_FLIP_CORNER_GEN" 0 "")
)
(defun c:TS_MATCH_PROPS (/)
  (Hsb_ScriptInsert "TS_MATCH_PROPS" 0 "")
)
(defun c:TS_WALL_POST (/)
  (Hsb_ScriptInsert "TS_WALL_POST" 0 "")
)
(defun c:TS_WALL_PROPERTIES_EDITOR (/)
  (Hsb_ScriptInsert "TS_WALL_PROPERTIES_EDITOR" 0 "")
)
(defun c:Alpine-MMImport (/)
  (Hsb_ScriptInsert "Alpine-MMImport" 0 "")
)
(defun c:Alpine-MMExport (/)
  (Hsb_ScriptInsert "Alpine-MMExport" 0 "")
)
(defun c:TS_WALL_HOLD_DOWN (/)
  (Hsb_ScriptInsert "TS_WALL_HOLD_DOWN" 0 "")
)
(defun c:TS_STUD_START (/)
  (Hsb_ScriptInsert "TS_STUD_START" 0 "")
)
(defun c:TS_WALL_X_BRACING (/)
  (Hsb_ScriptInsert "TS_WALL_X_BRACING" 0 "")
)
(defun c:GE_WALL_FLIP_CORNER_GEN (/)
  (Hsb_ScriptInsert "GE_WALL_FLIP_CORNER_GEN" 0 "")
)
(defun c:TS_WALL_CONNECTION_END_TO_END (/)
  (Hsb_ScriptInsert "TS_WALL_CONNECTION_END_TO_END" 0 "")
)
(defun c:TS_WALL_SECTION_BLOCKING (/)
  (Hsb_ScriptInsert "TS_WALL_SECTION_BLOCKING" 0 "")
)
(defun c:TS_WALL_SET_FRAMING_SHAPE (/)
  (Hsb_ScriptInsert "TS_WALL_SET_FRAMING_SHAPE" 0 "")
)
(defun c:TS_BUNDLE (/)
  (Hsb_ScriptInsert "TS_BUNDLE" 0 "")
)
(defun c:TS_BUNDLE_AUTO (/)
  (Hsb_ScriptInsert "TS_BUNDLE_AUTO" 0 "")
)
(defun c:TS_BUNDLE_LABELER (/)
  (Hsb_ScriptInsert "TS_BUNDLE_LABELER" 0 "")
)
(defun c:TS_BUNDLE_PANEL (/)
  (Hsb_ScriptInsert "TS_BUNDLE_PANEL" 0 "")
)
(defun c:TS_BUNDLE_PANEL_BLANK (/)
  (Hsb_ScriptInsert "TS_BUNDLE_PANEL_BLANK" 0 "")
)
(defun c:TS_RC (/)
  (setvar "cmdecho" 0)
  (command "netload" "C://Program Files//hsbSOFT//ITWhsbCAD2011//AlpineMMLink//hsb_ITWSoft.HsbCAD.ToolBarMgr.dll" )
  (command "_ITWREMOTECONNECT")
  (setvar "cmdecho" 1 )
)





;**********************Toggle osnaps to preffered value

(defun c:ssa (/)
  (setvar "osmode" 163)
  (princ)
  )
(defun c:ssb (/)
  (setvar "osmode" 0)
  (princ)
  )
  
;**********************Keyboard shortcuts for visual styles

(defun c:2d (/)
  (setvar "cmdecho" 0)
  (command "vscurrent" "2d" )
  (setvar "cmdecho" 1 )
  )

(defun c:3d (/)
  (setvar "cmdecho" 0)
  (command "vscurrent" "3d" )
  (setvar "cmdecho" 1 )
  )

(defun c:sd (/)
  (setvar "cmdecho" 0)
  (command "vscurrent" "Conceptual" )
  (command "VSEDGECOLOR" "250" )
  (command "VSSILHEDGES" "0" ) 
  (setvar "cmdecho" 1 )
  (princ)
  )
(defun c:gd (/)
  (setvar "cmdecho" 0)
  (command "vscurrent" "Hidden" )
  (setvar "cmdecho" 1 )
  )

(defun c:vs (/ vspercent)
  (setq vspercent (* -1 (getvar "vsfaceopacity") ) )
  (command "vsfaceopacity" vspercent )
  (princ)
  )

;; **********************MOVE COMMANDS***************************


(defun c:movex (/ ss ptso ptd ptre xDist)	;Move along X axis only
  (setvar "cmdecho" 0)
  (setq ss (ssget))
  (setq	ptso
	 (getpoint
	   "\n Select source point or Enter to type in distance along X axis"
	 )
  )
  (if (null ptso)
    (progn
      (setq xDist (getdist "\nType in or pick points for distance ")
	    ptso  (list 0.0 0.0 0.0)
	    ptd	  (list xDist 0.0 0.0)
      )
      (command ".move" ss "" "_non" ptso ptd)
      (princ)
    )
    (progn
      (setq ptre (getpoint "\n Select destination reference"))
      (setq ptd (list (car ptre) (cadr ptso) (caddr ptso)))
      (command ".move" ss "" "_non" ptso "_non" ptd)
      (setvar "cmdecho" 1)
      (princ)
    )
  )
)








(defun c:movez (/ ss ptso ptd ptre)	;MOve in Z direction
  (setvar "cmdecho" 0)
  (setq ss (ssget))
  (setq ptso (getpoint "\n Select source point or Enter to type in distance along Z axis"))
  (if (null ptso)
    (progn
      (setq xDist (getdist "\nType in or pick points for distance ")
	    ptso  (list 0.0 0.0 0.0)
	    ptd	  (list 0.0 0.0 xDist)
      )
      (command ".move" ss "" "_non" ptso "_non" ptd)
      (princ)
    )
    (progn
      (setq ptre (getpoint "\n Select destination reference"))
      (setq ptd (list (car ptso) (cadr ptso) (caddr ptre)))
      (command ".move" ss "" "_non" ptso "_non" ptd)
      (setvar "cmdecho" 1)
      (princ)
    )
  )
)



(defun c:movey (/ ss ptso ptre ptd)	;Move in Y only
  (setvar "cmdecho" 0)
  (setq ss (ssget))
  (setq	ptso
	 (getpoint
	   "\n Select source point or Enter to type in distance along Y axis"
	 )
  )
  (if (null ptso)
    (progn
      (setq xDist (getdist "\nType in or pick points for distance ")
	    ptso  (list 0.0 0.0 0.0)
	    ptd	  (list 0.0 xDist 0.0)
      )
      (command ".move" ss "" "_non" ptso "_non" ptd)
      (princ)
    )
    (progn
      (setq ptre (getpoint "\n Select destination reference"))
      (setq ptd (list (car ptso) (cadr ptre) (caddr ptso)))
      (command ".move" ss "" "_non" ptso "_non" ptd)
      (setvar "cmdecho" 1)
      (princ)
    )
  )
)




(defun c:movexy (/ ss ptso ptre ptd)	;Move in X,Y only
  (setvar "cmdecho" 0)
  (setq ss (ssget))
  (setq ptso (getpoint "\n Select source point"))
  (setq ptre (getpoint "\n Select destination reference"))
  (setq ptd (list (car ptre) (cadr ptre) (caddr ptso)))
  (command ".move" ss "" "_non" ptso "_non" ptd)
  (setvar "cmdecho" 1)
  (princ)
)


