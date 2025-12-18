from PIL import Image, ImageEnhance, ImageOps, ImageFilter
import os, random, math, uuid

# --- Configuration ---
base_dir = os.path.dirname(os.path.abspath(__file__))
size = (512, 512)
target_total = 255                    # 🔥 1,000 images per team
output_root = os.path.join(base_dir, "augmented_dataset")

# --- Extra augmentation helpers ---
def random_zoom(img):
    """Simulates different camera distances (close, medium, far)."""
    zoom_factor = random.uniform(0.85, 1.20)
    w, h = img.size
    new_w, new_h = int(w * zoom_factor), int(h * zoom_factor)

    img = img.resize((new_w, new_h), Image.Resampling.LANCZOS)

    if zoom_factor > 1:
        # Crop center
        left = (new_w - w) // 2
        top = (new_h - h) // 2
        img = img.crop((left, top, left + w, top + h))
    else:
        # Pad background to original size
        background = Image.new("RGB", (w, h)) 
        background.paste(img, ((w - new_w) // 2, (h - new_h) // 2))
        img = background

    return img


def random_background_effect(img):
    """Simulates background blur, noise, or tint."""
    choice = random.choice(["blur", "noise", "tint", "none"])

    if choice == "blur":
        return img.filter(ImageFilter.GaussianBlur(radius=random.uniform(1, 2)))

    elif choice == "noise":
        noise = Image.effect_noise(img.size, random.randint(20, 40))
        noise = noise.convert("RGB")
        return Image.blend(img, noise, 0.15)

    elif choice == "tint":
        tint_color = random.choice([
            (255, 230, 230),
            (230, 255, 230),
            (230, 230, 255)
        ])
        overlay = Image.new("RGB", img.size, tint_color)
        return Image.blend(img, overlay, 0.15)

    return img


print("\n📸 Dataset Augmentation Started!")

# --- Loop through each team folder ---
for team_name in os.listdir(base_dir):
    team_path = os.path.join(base_dir, team_name)

    if not os.path.isdir(team_path) or team_name in ["__pycache__", "augmented_dataset"]:
        continue

    print(f"\n🏀 Processing team: {team_name}")

    input_folder = team_path
    output_folder = os.path.join(output_root, team_name)
    os.makedirs(output_folder, exist_ok=True)

    # Count existing images
    existing_images = [
        f for f in os.listdir(output_folder)
        if f.lower().endswith(('.jpg', '.jpeg', '.png'))
    ]

    if len(existing_images) >= target_total:
        print(f"⏩ '{team_name}' already has {len(existing_images)} images.")
        continue

    # Original images
    image_files = [
        f for f in os.listdir(input_folder)
        if f.lower().endswith(('.jpg', '.jpeg', '.png'))
    ]

    if not image_files:
        print(f"⚠️ No images found in {input_folder}")
        continue

    num_images = len(image_files)
    num_augmented = max(math.ceil(target_total / num_images) - 1, 0)

    print(f"Found {num_images} originals → will generate {num_augmented} augments per image.\n")

    created_count = 0

    for filename in image_files:
        img_path = os.path.join(input_folder, filename)
        base_name = os.path.splitext(filename)[0]

        img = Image.open(img_path).convert("RGB")
        img = ImageOps.fit(img, size, method=Image.Resampling.LANCZOS)

        # Save resized original
        orig_path = os.path.join(output_folder, f"{base_name}_orig.jpg")
        if not os.path.exists(orig_path):
            img.save(orig_path)
            created_count += 1

        # Generate augmentations
        for i in range(num_augmented):
            aug = img.copy()

            # Apply effects
            if random.random() < 0.90: aug = random_zoom(aug)
            if random.random() < 0.95:
                aug = aug.rotate(random.uniform(-20, 20), resample=Image.Resampling.BILINEAR)
            if random.random() < 0.85:
                aug = ImageEnhance.Brightness(aug).enhance(random.uniform(0.6, 1.4))
                aug = ImageEnhance.Contrast(aug).enhance(random.uniform(0.7, 1.5))
                aug = ImageEnhance.Color(aug).enhance(random.uniform(0.6, 1.4))
            if random.random() < 0.7: aug = random_background_effect(aug)

            unique_id = uuid.uuid4().hex[:8]
            aug_path = os.path.join(output_folder, f"{base_name}_aug_{i}_{unique_id}.jpg")
            aug.save(aug_path)
            created_count += 1

        # Stop if target reached
        if len(os.listdir(output_folder)) >= target_total:
            break

    print(f"✅ Added {created_count} images to '{team_name}'")

print("\n🏁 All teams processed successfully!")
