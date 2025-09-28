SRC_DIR   := src
OBJ_DIR   := obj
BIN_DIR   := bin

ISPC      := ispc
CXX       := g++
CCWIN     := cl

CXXFLAGS  := -static-libgcc -static-libstdc++ -lm
ISPCFLAGS := --arch=x86-64

EXECUTABLE := newton

ISPC_FILES := $(wildcard $(SRC_DIR)/*.ispc)
CPP_FILES  := $(wildcard $(SRC_DIR)/*.cpp)

ISPC_OBJS  := $(patsubst $(SRC_DIR)/%.ispc,$(OBJ_DIR)/%.o,$(ISPC_FILES))
CPP_OBJS   := $(patsubst $(SRC_DIR)/%.cpp,$(OBJ_DIR)/%.o,$(CPP_FILES))
ISPC_OBJS_MSVC := $(patsubst $(SRC_DIR)/%.ispc,$(OBJ_DIR)/%_ispc.obj,$(ISPC_FILES))
CPP_OBJS_MSVC  := $(patsubst $(SRC_DIR)/%.cpp,$(OBJ_DIR)/%.obj,$(CPP_FILES))

TARGET := $(BIN_DIR)/$(EXECUTABLE)




all: $(TARGET)

# MINGW
$(OBJ_DIR)/%.o: $(SRC_DIR)/%.ispc | $(OBJ_DIR)
	$(ISPC) $(ISPCFLAGS) -o $@ $<

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.cpp | $(OBJ_DIR)
	$(CXX) -c -o $@ $< $(CXXFLAGS)

$(TARGET): $(ISPC_OBJS) $(CPP_OBJS) | $(BIN_DIR)
	$(CXX) -o $@ $^ $(CXXFLAGS)

run:
	$(TARGET)

# MSVC
msvc: $(BIN_DIR)/$(EXECUTABLE).exe

$(OBJ_DIR)/%_ispc.obj: $(SRC_DIR)/%.ispc | $(OBJ_DIR)
	$(ISPC) -o $@ --arch=x86 $<

$(BIN_DIR)/$(EXECUTABLE).exe: $(CPP_OBJS_MSVC) $(ISPC_OBJS_MSVC) | $(BIN_DIR)
	$(CCWIN) /EHsc /O2 /Fe:$@ $(CPP_OBJS_MSVC) $(ISPC_OBJS_MSVC) /link /machine:x86

$(OBJ_DIR)/%.obj: $(SRC_DIR)/%.cpp | $(OBJ_DIR)
	$(CCWIN) /EHsc /O2 /c /Fo$@ $<

$(OBJ_DIR):
	mkdir -p $(OBJ_DIR)

$(BIN_DIR):
	mkdir -p $(BIN_DIR)

clean:
	rm -f $(OBJ_DIR)/* $(BIN_DIR)/*

.PHONY: all run msvc convert clean
