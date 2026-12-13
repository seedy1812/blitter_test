#these are the folder i will outpu the files to
DEP_DIR=dep
OBJ_DIR=obj
LIB_DIR=lib

# if these eXternal dependencies change  then rebuild
XPEDS		= makefile

# these are the c include folder - not including system include folders
INC =../include

#setting for c compiler
CC			= zcc
CINC_DIR	= $(foreach d, $(INC), -I$d)
CBASE_FLAGS = +zxn -vn  -pragma-include:zpragma.inc 
CFLAGS_DATA = $(CBASE_FLAGS) $(CINC_FILES) -c --c-code-in-asm --max-allocs-per-node300000 -o $@ $<
CFLAGS_CODE = $(CFLAGS_DATA) -SO3 --opt-code-size --list  -Cc-gcline  -DWINDOW_PAGE=40

#setiings for dependency generation
DEP_CC		= zcc 
DEP_FLAGS	= +zxn -M 

## find out which files we are going to use

C_FILES		=$(wildcard *.c)
ASM_FILES	=$(wildcard *.asm)
S_FILES	    =$(wildcard *.s)

# figure out the dependancy files for the .c files 
C_DEPS		=$(C_FILES:%.c=$(DEP_DIR)/%.dep)
ASM_DEPS	=$(C_FILES:%.asm=$(DEP_DIR)/%.dep)
S_DEPS		=$(C_FILES:%.s=$(DEP_DIR)/%.dep)

# and the output .obj files
C_OBJS		=$(C_FILES:%.c=$(OBJ_DIR)/%.o)
ASM_OBJS	=$(ASM_FILES:%.asm=$(OBJ_DIR)/%.o)
S_OBJS      =$(S_FILES:%.s=$(OBJ_DIR)/%.o)

#These are all the obj files neeeded
ALL_OBJS	= $(ASM_OBJS) $(S_OBJS) $(C_OBJS)
ALL_DEPS	=$(C_DEPS)

runme.nex:  $(ALL_OBJS) $(ALL_DEPS) $(XPEDS)
	@echo  INFO $(ALL_OBJS) $(ALL_DEPS)  $(XPEDS)
	$(CC) $(CBASE_FLAGS) -m  -startup=1 $(ALL_OBJS)  -o $@ -create-app -subtype=nex


$(OBJ_DIR)/window.o: window.asm $(DEP_DIR)/window.dep $(XPEDS)
	@echo assembling $<
	$(CC) $(CFLAGS_CODE)  -datasegWINDOW_SEG


$(OBJ_DIR)/HoH_Incbin.o: HoH_Incbin.asm $(DEP_DIR)/HoH_Incbin.dep $(XPEDS)
#$(OBJ_DIR)/Alien8_Incbin.o: Alien8_Incbin.s $(DEP_DIR)/Alien8_Incbin.dep $(XPEDS)
	@echo assembling $<
	$(CC) $(CFLAGS_CODE)  -datasegINCBIN_SEG -Ca-DNEXT_PAGE=30

# Kernel section
$(OBJ_DIR)/Kernel.o: Kernel.asm $(XPEDS)
	@echo assembling $<
	$(CC) $(CFLAGS_CODE) --codesegPAGE_02_KERNEL_CODE --constsegPAGE_02_KERNEL_CODE

$(OBJ_DIR)/IRQs.o: IRQs.asm  $(XPEDS)
	@echo assembling $<
	$(CC) $(CFLAGS_DATA) --codesegPAGE_02_KERNEL_IRQ --codesegPAGE_02_KERNEL_IRQ

$(DEP_DIR)/%.dep: %.c $(XPEDS)
	@echo dependancy $< $@
	$(DEP_CC) $(DEP_FLAGS) $< -MF $@ 

$(OBJ_DIR)/%.o: %.c $(DEP_DIR)/%.dep $(XPEDS)
	@echo compiling $< $@
	$(CC) $(CFLAGS_CODE) 


$(DEP_DIR)/%.dep: %.s $(XPEDS)
	@echo dependancy $< $@
	$(DEP_CC) $(DEP_FLAGS) $< -MF $@ 

$(DEP_DIR)/%.dep: %.asm $(XPEDS)
	@echo dependancy $< $@
	$(DEP_CC) $(DEP_FLAGS) $< -MF $@ 

$(OBJ_DIR)/%.o: %.s   $(XPEDS)
	@echo assembling $<
	$(CC) $(CFLAGS_DATA)

$(OBJ_DIR)/%.o: %.asm   $(XPEDS)
	@echo assembling $<
	$(CC) $(CFLAGS_DATA)

# specialized build rules

clean:
	@echo Cleaning Files
	@del /q /f $(OBJ_DIR)\*.o
	@del /q /f $(DEP_DIR)\*.dep
	@del /q /f *.lis *.i
	@del /q /f *.bin *.nex *.map

# ihclude any dep files
-include $(C_DEPS)


