// 3D histology TIFF stack macro
// Exact workflow:
// 1. Open TIFF images from folder
// 2. Image > Stacks > Tools > Concatenate
// 3. Image > Type > RGB Color
// 4. Save as TIFF

input_dir = getDirectory("Choose folder containing TIFF images");
output_dir = getDirectory("Choose output folder");
sample_name = getString("Sample name:", "sample001");

stack_title = sample_name + "_concatenated";
output_path = output_dir + sample_name + "_rgb_stack.tif";

// Close currently open images
while (nImages > 0) {
    selectImage(nImages);
    close();
}

// Get file list
list = getFileList(input_dir);
Array.sort(list);

// Open TIFF files and store their window titles
opened_count = 0;
titles = newArray(500);

for (i = 0; i < list.length; i++) {
    file_name = list[i];

    if (
        endsWith(file_name, ".tif") ||
        endsWith(file_name, ".tiff") ||
        endsWith(file_name, ".TIF") ||
        endsWith(file_name, ".TIFF")
    ) {
        open(input_dir + file_name);
        titles[opened_count] = getTitle();
        opened_count++;
    }
}

if (opened_count < 2) {
    exit("Need at least 2 TIFF images to concatenate. Found: " + opened_count);
}

print("Opened " + opened_count + " TIFF files.");

// Build explicit Concatenate command options
options = "title=[" + stack_title + "]";

for (i = 0; i < opened_count; i++) {
    options = options + " image" + (i + 1) + "=[" + titles[i] + "]";
}

// Keep source windows open, matching the manual Concatenate behavior
options = options + " open";

print("Concatenate options:");
print(options);

// Run exact manual step:
// Image > Stacks > Tools > Concatenate
run("Concatenate...", options);

// Select concatenated stack
selectWindow(stack_title);

// Run exact manual step:
// Image > Type > RGB Color
run("RGB Color");

// Save final RGB stack
saveAs("Tiff", output_path);

print("DONE.");
print("Saved RGB stack to:");
print(output_path);