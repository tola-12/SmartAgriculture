<?php

namespace Database\Seeders;

use App\Models\Crop;
use App\Models\CultivationGuide;
use App\Models\PestDisease;
use App\Models\SeedBatch;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class CropDataSeeder extends Seeder
{
    public function run(): void
    {
        // 1. បង្កើតគណនី Admin សម្រាប់ធ្វើតេស្តក្នុងបរិយាកាស Non-production
        if (! app()->isProduction()) {
            User::firstOrCreate(
                ['email' => 'admin@smartagri.com'],
                [
                    'name' => 'Tola Admin',
                    'password' => Hash::make('12345678'),
                    'role' => 'admin',
                ]
            );
        }

        // 2. បង្កើតឬទាញយកដំណាំ ស្រូវ (Rice)
        $rice = Crop::firstOrCreate(
            ['name_en' => 'Rice'],
            [
                'name_kh' => 'ស្រូវ',
                'scientific_name' => 'Oryza sativa',
                'description_kh' => 'ស្រូវគឺជាដំណាំស្បៀងអាហារចម្បងរបស់ប្រជាជនកម្ពុជា ដែលដាំដុះទាំងនៅរដូវវស្សា និងរដូវប្រាំង ជាពិសេសនៅតំបន់ទំនាបកណ្តាល និងខេត្តបាត់ដំបង។',
                'source_name' => 'Synthetic Sample Data',
                'is_verified' => false,
            ]
        );

        // បញ្ចូលដំណាក់កាលដាំដុះស្រូវ
        CultivationGuide::firstOrCreate(
            ['crop_id' => $rice->id, 'step_order' => 1],
            [
                'stage_name_kh' => 'ដំណាក់កាលទី ១៖ ការរៀបចំដី និងជ្រើសរើសពូជ',
                'instructions_kh' => 'ភ្ជួររាស់ដីឱ្យបាន ២-៣ ដង ដើម្បីកម្ចាត់ស្មៅ និងពង្រាបដីឱ្យស្មើល្អ។ ជ្រើសរើសគ្រាប់ពូជសុទ្ធដែលមានអត្រាដំណុះលើសពី ៨៥%។',
                'duration_days' => 14,
            ]
        );

        CultivationGuide::firstOrCreate(
            ['crop_id' => $rice->id, 'step_order' => 2],
            [
                'stage_name_kh' => 'ដំណាក់កាលទី ២៖ ការសាបព្រោះ និងស្ទូង',
                'instructions_kh' => 'ត្រាំគ្រាប់ពូជរយៈពេល ២៤ ម៉ោង និងផ្អាប់ ២៤-៣៦ ម៉ោងមុនពេលព្រោះ ឬសាបដើម្បីយកសំណាបស្ទូងនៅអាយុ ២០-២៥ ថ្ងៃ។',
                'duration_days' => 25,
            ]
        );

        // បញ្ចូលជំងឺ/សត្វល្អិតស្រូវ
        PestDisease::firstOrCreate(
            ['crop_id' => $rice->id, 'name_kh' => 'មមាចត្នោត (Brown Planthopper)'],
            [
                'type' => 'pest',
                'symptoms_kh' => 'ដើមស្រូវប្រែពណ៌លឿង រួចក្រៀមស្វិតជាដុំៗ (ឆេះមមាច) នៅគល់ស្រូវ។',
                'prevention_kh' => 'កុំព្រោះស្រូវញឹកពេក ជៀសវាងការប្រើជីអ៊ុយរ៉េលើសកម្រិត និងរក្សាសត្វមានប្រយោជន៍ក្នុងស្រែ។',
                'treatment_kh' => 'បង្ហូរទឹកចេញពីស្រែរយៈពេល ៣-៤ ថ្ងៃ និងប្រើថ្នាំកម្ចាត់សត្វល្អិតតាមការណែនាំរបស់អ្នកជំនាញ។',
            ]
        );

        // 3. បង្កើតឬទាញយកដំណាំ ប៉េងប៉ោះ (Tomato)
        $tomato = Crop::firstOrCreate(
            ['name_en' => 'Tomato'],
            [
                'name_kh' => 'ប៉េងប៉ោះ',
                'scientific_name' => 'Solanum lycopersicum',
                'description_kh' => 'ប៉េងប៉ោះគឺជាដំណាំបន្លែផ្លែដ៏ពេញនិយម ដែលត្រូវការដីធូរ ជ្រាបទឹកល្អ និងការធ្វើទ្រើងដើម្បីការពារផ្លែកុំឱ្យរលួយ។',
                'source_name' => 'Synthetic Sample Data',
                'is_verified' => false,
            ]
        );

        CultivationGuide::firstOrCreate(
            ['crop_id' => $tomato->id, 'step_order' => 1],
            [
                'stage_name_kh' => 'ដំណាក់កាលទី ១៖ ការបណ្តុះកូន និងលើករង',
                'instructions_kh' => 'បណ្តុះគ្រាប់ក្នុងថាសបណ្តុះរយៈពេល ២០-២៥ ថ្ងៃ។ លើករងកម្ពស់ ២៥-៣០ សង់ទីម៉ែត្រ ដើម្បីការពារការជាំទឹក។',
                'duration_days' => 25,
            ]
        );

        PestDisease::firstOrCreate(
            ['crop_id' => $tomato->id, 'name_kh' => 'ជំងឺរលួយគល់ និងស្លឹក (Early Blight)'],
            [
                'type' => 'disease',
                'symptoms_kh' => 'មានស្នាមអុចពណ៌ត្នោតចាស់ជាវង់មូលៗនៅលើស្លឹកចាស់ផ្នែកខាងក្រោម ហើយស្លឹកប្រែពណ៌លឿងជ្រុះ។',
                'prevention_kh' => 'ដាំឆ្លាស់មុខដំណាំ កាត់ស្លឹកចាស់ៗផ្នែកខាងក្រោមចោលដើម្បីឱ្យខ្យល់ចេញចូលល្អ និងស្រោចទឹកនៅគល់។',
                'treatment_kh' => 'បេះស្លឹកដែលមានជំងឺយកទៅដុតចោល និងបាញ់ថ្នាំកម្ចាត់ផ្សិតដែលមានសារធាតុសកម្មសមស្រប។',
            ]
        );

        // 4. Seed Corn (ពោត) with Cultivation Guides & Pests/Diseases
        $corn = Crop::firstOrCreate(
            ['name_en' => 'Corn'],
            [
                'name_kh' => 'ពោត',
                'scientific_name' => 'Zea mays',
                'description_kh' => 'ពោតជាដំណាំកសិ-ឧស្សាហកម្មដ៏សំខាន់នៅខេត្តបាត់ដំបង និងតំបន់ទំនាបភាគពាយ័ព្យ។ វាត្រូវការដីធូរ មានជីជាតិល្អ មិនដក់ទឹក និងពន្លឺថ្ងៃគ្រប់គ្រាន់ ដើម្បីទទួលបានទិន្នផលខ្ពស់ក្នុងរយៈពេល ៧៥ ទៅ ៩៥ ថ្ងៃ។',
                'source_name' => 'Battambang Provincial Department of Agriculture',
                'is_verified' => true,
            ]
        );

        CultivationGuide::firstOrCreate(
            ['crop_id' => $corn->id, 'step_order' => 1],
            [
                'stage_name_kh' => 'ការរៀបចំដី និងការជ្រើសរើសពូជ',
                'instructions_kh' => 'ភ្ជួរដីជម្រៅ ២០-២៥ ស.ម ហាលដីរយៈពេល ៧ ថ្ងៃ រួចរាស់បំបែកដីឱ្យម៉ដ្ឋ។ ជ្រើសរើសគ្រាប់ពូជពោតកូនកាត់ដែលមានអត្រាដំណុះលើសពី ៨៥%។',
                'duration_days' => 7,
            ]
        );

        CultivationGuide::firstOrCreate(
            ['crop_id' => $corn->id, 'step_order' => 2],
            [
                'stage_name_kh' => 'ការដាំដុះ និងការដាក់ជីទ្រាប់បាត',
                'instructions_kh' => 'ដាំចន្លោះរង ៧០ ស.ម និងចន្លោះគុម្ព ២៥ ស.ម (១-២ គ្រាប់ក្នុងមួយរណ្តៅ ជម្រៅ ៣-៥ ស.ម) ដោយដាក់ជីកំប៉ុស ឬជី NPK 15-15-15 ទ្រាប់បាត។',
                'duration_days' => 14,
            ]
        );

        CultivationGuide::firstOrCreate(
            ['crop_id' => $corn->id, 'step_order' => 3],
            [
                'stage_name_kh' => 'ការថែទាំ ជម្រះស្មៅ និងបំប៉នជីលើកទី ២',
                'instructions_kh' => 'ជម្រះស្មៅ និងពូនគល់នៅអាយុ ២០-២៥ ថ្ងៃ រួចបំប៉នជីអ៊ុយរ៉េ (46-0-0) និងស្រោចទឹកឱ្យបានគ្រប់គ្រាន់ជាពិសេសពេលពោតចេញផ្កា។',
                'duration_days' => 45,
            ]
        );

        CultivationGuide::firstOrCreate(
            ['crop_id' => $corn->id, 'step_order' => 4],
            [
                'stage_name_kh' => 'ការប្រមូលផល',
                'instructions_kh' => 'ប្រមូលផលនៅអាយុ ៧៥-៩៥ ថ្ងៃ នៅពេលសំបកផ្លែពោតប្រែជាពណ៌លឿងត្នោត ហើយគ្រាប់រឹងល្អ (សំណើមគ្រាប់ក្រោម ២៥%)។',
                'duration_days' => 15,
            ]
        );

        PestDisease::firstOrCreate(
            ['crop_id' => $corn->id, 'name_kh' => 'ដង្កូវហ្វូង (Fall Armyworm)'],
            [
                'type' => 'pest',
                'symptoms_kh' => 'ស្លឹកខ្ចីមានស្នាមឆ្លុះថ្លា ឬរហែកជាប្រហោងធំៗ ព្រមទាំងមានលាមកដង្កូវពណ៌លឿងត្នោតនៅក្នុងបណ្តូលពោត។',
                'prevention_kh' => 'សម្អាតស្មៅជុំវិញចម្ការ ដាំដំណាំឆ្លាស់មុខ និងពិនិត្យចម្ការជាប្រចាំនៅពេលពោតអាយុ ១០-៣០ ថ្ងៃ។',
                'treatment_kh' => 'ប្រើថ្នាំជីវសាស្ត្រ Bacillus thuringiensis (Bt) ឬ Emamectin benzoate បាញ់ចំបណ្តូលពោតនៅពេលព្រឹកព្រលឹម ឬពេលល្ងាច។',
            ]
        );

        PestDisease::firstOrCreate(
            ['crop_id' => $corn->id, 'name_kh' => 'ជំងឺផ្សិតស្លឹក (Northern Corn Leaf Blight)'],
            [
                'type' => 'disease',
                'symptoms_kh' => 'មានស្នាមជាំវែងៗរាងដូចកូនទូកពណ៌ប្រផេះបៃតងនៅលើស្លឹកក្រោម រួចរាលដាលឡើងស្លឹកលើ។',
                'prevention_kh' => 'ប្រើពូជធន់ជំងឺ កុំដាំញឹកពេក និងប្រមូលកាកសំណល់ដើមពោតចាស់ៗដុតចោលក្រោយប្រមូលផល។',
                'treatment_kh' => 'បាញ់ថ្នាំការពារផ្សិត Mancozeb ឬ Azoxystrobin តាមកម្រិតណែនាំនៅពេលចាប់ផ្តើមឃើញរោគសញ្ញាដំបូង។',
            ]
        );

        // 5. Sample QR Seed Batch for Traceability Demo
        SeedBatch::firstOrCreate(
            ['batch_code' => 'NUBB-CORN-2026-001'],
            [
                'crop_id' => $corn->id,
                'variety_name_kh' => 'ពូជពោតកូនកាត់ NUBB-H1',
                'producer_name' => 'NUBB Seed Lab',
                'origin_province' => 'Battambang',
                'germination_rate' => 93.5,
                'production_date' => '2026-01-15',
                'expiry_date' => '2027-01-15',
                'is_authentic' => true,
            ]
        );
    }
}
