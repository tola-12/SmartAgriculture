<?php

namespace Database\Seeders;

use App\Models\Crop;
use App\Models\CultivationGuide;
use App\Models\PestDisease;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class CropDataSeeder extends Seeder
{
    public function run(): void
    {
        // 1. បង្កើតគណនី Admin សម្រាប់ធ្វើតេស្ត (ប្រសិនបើមិនទាន់មាន)
        User::firstOrCreate(
            ['email' => 'admin@smartagri.com'],
            [
                'name' => 'Tola Admin',
                'password' => Hash::make('12345678'),
                'role' => 'admin',
            ]
        );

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
    }
}
